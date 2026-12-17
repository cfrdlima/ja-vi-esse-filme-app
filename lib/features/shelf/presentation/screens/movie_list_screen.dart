import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/retry_wait.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/media/by_media_kind.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/action_snack_bar.dart';
import '../../../../core/widgets/poster_grid.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_fade_in.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/movie_list.dart';
import '../../domain/entities/shelf_title.dart';
import '../../domain/repositories/movie_lists_repository.dart';
import '../../domain/repositories/shelf_repository.dart';
import '../../domain/repositories/title_copy_source.dart';
import '../../domain/usecases/add_movie_to_list.dart';
import '../../domain/usecases/expired_copy_renewer.dart';
import '../state/movie_list_notifier.dart';
import '../state/movie_list_state.dart';
import '../state/shelf_tab_notifier.dart';
import '../widgets/delete_list_dialog.dart';
import '../widgets/list_name_dialog.dart';
import '../widgets/shelf_titles_view.dart';
import '../widgets/write_notice.dart';

/// Uma lista personalizada, empilhada na aba Estante (override `estante.md`,
/// decisão 019). Lê do contexto o [MovieListsRepository], o
/// [ShelfRepository], as fontes das cópias e o [AuthRepository].
class MovieListScreen extends StatelessWidget {
  const MovieListScreen({required this.listId, this.initial, super.key});

  final String listId;

  /// A lista tocada na Estante, para o nome já aparecer; nula na URL direta.
  final MovieList? initial;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final lists = context.read<MovieListsRepository>();
        return MovieListNotifier(
          listId: listId,
          initial: initial?.id == listId ? initial : null,
          lists: lists,
          addMovie: AddMovieToList(lists),
          copySource: context.read<ByMediaKind<TitleCopySource>>().movies,
          now: () => DateTime.now().toUtc(),
          account: context.read<AuthRepository>().authStateChanges,
        );
      },
      child: const _MovieListScaffold(),
    );
  }
}

class _MovieListScaffold extends StatelessWidget {
  const _MovieListScaffold();

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<MovieListNotifier>();
    final l10n = AppLocalizations.of(context);
    final state = notifier.state;
    return Scaffold(
      appBar: AppBar(
        title: switch (state) {
          MovieListFound(:final list) => Text(
            list.name.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          _ => Text(l10n.shelfTabLists),
        },
        actions: [
          if (state case MovieListFound(:final list, deleting: false))
            _ListMenu(list: list),
        ],
      ),
      body: switch (state) {
        // Sem entrada aqui: a lista encontrada abre a grade, que já entra com
        // o seu próprio skeleton, e os dois em sequência piscariam.
        MovieListLoading() => PosterGridSkeleton(label: l10n.shelfLoading),
        MovieListError(:final failure) => StateFadeIn(
          child: StateMessage(
            message: failureMessage(l10n, failure),
            action: RetryButton.filled(
              onPressed: notifier.retry,
              wait: retryWaitOf(failure),
            ),
          ),
        ),
        MovieListGone() => _BackToLists(
          key: const ValueKey('gone'),
          message: l10n.listGone,
        ),
        MovieListSignedOut() => _BackToLists(
          key: const ValueKey('signedOut'),
          message: l10n.listSignedOut,
        ),
        MovieListFound(:final list, :final deleting) => Column(
          children: [
            if (deleting)
              LinearProgressIndicator(
                semanticsLabel: l10n.listsDeleting(list.name.value),
              ),
            Expanded(
              child: _ListMovies(
                // Outra lista é outro notifier, com outra assinatura.
                key: ValueKey(list.id),
                list: list,
              ),
            ),
          ],
        ),
      },
    );
  }
}

class _BackToLists extends StatelessWidget {
  const _BackToLists({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => StateFadeIn(
    child: StateMessage(
      message: message,
      action: FilledButton(
        onPressed: () => context.go(AppRoutes.shelf),
        child: Text(AppLocalizations.of(context).listBackToLists),
      ),
    ),
  );
}

class _ListMovies extends StatelessWidget {
  const _ListMovies({required this.list, super.key});

  final MovieList list;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ChangeNotifierProvider(
      create: (context) {
        final lists = context.read<MovieListsRepository>();
        final shelf = context.read<ByMediaKind<ShelfRepository>>().movies;
        final source = context.read<ByMediaKind<TitleCopySource>>().movies;
        return ShelfTabNotifier(
          watchPage: (limit) => lists.watchList(list, limit: limit),
          account: context.read<AuthRepository>().authStateChanges,
          newRenewer: () => ExpiredCopyRenewer(
            shelf: shelf,
            source: source,
            now: () => DateTime.now().toUtc(),
          ),
        );
      },
      child: ShelfTitlesView(
        kind: MediaKind.movies,
        emptyMessage: l10n.listEmpty,
        scrollKey: 'lista-${list.id}',
        detailsPath: (titleId) =>
            AppRoutes.movieDetails(AppRoutes.shelfList(list.id), titleId),
        onLongPress: (movie) => unawaited(_offerRemoval(context, movie)),
        longPressLabel: l10n.listRemoveMovie,
        hint: l10n.listRemoveHint,
      ),
    );
  }

  /// A folha do toque longo, com o título do filme e o "Tirar da lista".
  Future<void> _offerRemoval(BuildContext context, ShelfTitle movie) async {
    final remove = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (_) => _RemovalSheet(movie: movie),
    );
    if (remove != true || !context.mounted) return;
    final notifier = context.read<MovieListNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    // O aviso com o "Desfazer" sai na hora: offline, o servidor pode levar
    // horas para confirmar, e o filme já some da grade (`/revisar` da
    // sessão 029). Só a recusa aparece depois.
    showActionSnackBar(
      messenger: messenger,
      message: l10n.listMovieRemoved,
      actionLabel: l10n.listUndo,
      onAction: () => unawaited(
        runWithNotice(messenger, l10n, () => notifier.undoRemove(movie)),
      ),
    );
    await runWithNotice(messenger, l10n, () async {
      try {
        await notifier.removeMovie(movie);
      } on Failure {
        // O filme voltou à grade: o "Desfazer" não vale mais.
        messenger.removeCurrentSnackBar();
        rethrow;
      }
    });
  }
}

class _RemovalSheet extends StatelessWidget {
  const _RemovalSheet({required this.movie});

  final ShelfTitle movie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    // A cópia vencida não aparece como atual (decisão 013).
    final title = movie.isCopyExpired(DateTime.now().toUtc())
        ? l10n.shelfMovieCopyUpdating
        : movie.copy.title;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.lg),
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            SizedBox(height: spacing.sm),
            ListTile(
              leading: const Icon(Icons.playlist_remove),
              title: Text(l10n.listRemoveMovie),
              onTap: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ListAction { rename, delete }

class _ListMenu extends StatelessWidget {
  const _ListMenu({required this.list});

  final MovieList list;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<_ListAction>(
      tooltip: l10n.listsOptions(list.name.value),
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => unawaited(_onAction(context, action)),
      itemBuilder: (_) => [
        PopupMenuItem(value: _ListAction.rename, child: Text(l10n.listsRename)),
        PopupMenuItem(value: _ListAction.delete, child: Text(l10n.listsDelete)),
      ],
    );
  }

  Future<void> _onAction(BuildContext context, _ListAction action) async {
    final notifier = context.read<MovieListNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case _ListAction.rename:
        final name = await ListNameDialog.show(context, initial: list.name);
        if (name == null || name == list.name) return;
        await runWithNotice(messenger, l10n, () => notifier.rename(name));
      case _ListAction.delete:
        if (!await DeleteListDialog.confirm(context, list)) return;
        if (!context.mounted) return;
        final router = GoRouter.of(context);
        await runWithNotice(messenger, l10n, () async {
          await notifier.delete();
          router.go(AppRoutes.shelf);
        }, onSuccess: SnackBar(content: Text(l10n.listsDeleted)));
    }
  }
}
