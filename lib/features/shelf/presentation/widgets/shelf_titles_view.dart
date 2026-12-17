import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/retry_wait.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/paging/paged_state.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/poster_grid.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_fade_in.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../movies/domain/entities/movie.dart';
import '../../../movies/presentation/widgets/movie_poster.dart';
import '../../../movies/presentation/widgets/poster_hero.dart';
import '../../../series/domain/entities/series.dart';
import '../../../series/presentation/widgets/series_poster.dart';
import '../../../series/presentation/widgets/series_poster_hero.dart';
import '../../domain/entities/shelf_title.dart';
import '../state/shelf_tab_notifier.dart';
import '../state/shelf_tab_state.dart';

/// Os 4 estados de uma grade da Estante, com o [ShelfTabNotifier] do
/// contexto: as abas das marcas e a tela de uma lista (decisão 019).
class ShelfTitlesView extends StatelessWidget {
  const ShelfTitlesView({
    required this.kind,
    required this.emptyMessage,
    required this.scrollKey,
    required this.detailsPath,
    this.heroListenable,
    this.withHero,
    this.onLongPress,
    this.longPressLabel,
    this.hint,
    this.emptyAction,
    this.cappedMessage,
    super.key,
  });

  final MediaKind kind;
  final String emptyMessage;
  final String scrollKey;

  /// Onde ficam os Detalhes do título, na pilha de quem mostra a grade.
  final String Function(int titleId) detailsPath;

  /// Avisa quando o [withHero] pode ter mudado.
  final Listenable? heroListenable;

  /// Se os pôsteres têm o Hero agora; sem ele, sempre têm.
  final bool Function()? withHero;

  /// O toque longo num pôster, também oferecido ao leitor de tela como a
  /// ação [longPressLabel].
  final ValueChanged<ShelfTitle>? onLongPress;
  final String? longPressLabel;

  /// Uma linha acima da grade, que rola com ela.
  final String? hint;

  /// O botão do vazio; sem ele, o que leva ao Descobrir.
  final Widget? emptyAction;

  /// O rodapé do teto; sem ele, "os mais recentes".
  final String? cappedMessage;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ShelfTabNotifier>();
    final l10n = AppLocalizations.of(context);
    return switch (notifier.state) {
      // Sem conta, a tela inteira já é o convite; o deslogado só aparece
      // aqui no instante em que a conta sai.
      ShelfTabLoading() || ShelfTabSignedOut() => StateFadeIn(
        key: const ValueKey('loading'),
        child: PosterGridSkeleton(label: l10n.shelfLoading),
      ),
      ShelfTabEmpty() => StateFadeIn(
        key: const ValueKey('empty'),
        child: StateMessage(
          message: emptyMessage,
          action:
              emptyAction ??
              FilledButton(
                onPressed: () => context.go(AppRoutes.discover),
                child: Text(switch (kind) {
                  MediaKind.movies => l10n.shelfDiscoverMovies,
                  // O Descobrir abre nos filmes: o botão não promete as séries.
                  MediaKind.series => l10n.shelfGoToDiscover,
                }),
              ),
        ),
      ),
      ShelfTabError(:final failure) => StateFadeIn(
        key: const ValueKey('error'),
        child: StateMessage(
          message: failureMessage(l10n, failure),
          action: RetryButton.filled(
            onPressed: notifier.retry,
            wait: retryWaitOf(failure),
          ),
        ),
      ),
      final ShelfTabReady state => PosterGridWidthGuard(
        child: _ShelfGrid(
          state: state,
          view: this,
          onLoadMore: notifier.loadMore,
          onRetry: notifier.retry,
        ),
      ),
    };
  }
}

class _ShelfGrid extends StatefulWidget {
  const _ShelfGrid({
    required this.state,
    required this.view,
    required this.onLoadMore,
    required this.onRetry,
  });

  final ShelfTabReady state;
  final ShelfTitlesView view;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;

  @override
  State<_ShelfGrid> createState() => _ShelfGridState();
}

class _ShelfGridState extends State<_ShelfGrid> {
  // Pede mais quando faltam cerca de 2 telas para o fim, como o Descobrir.
  // O notifier ignora o pedido sem mais filmes ou com outro a caminho.
  static const _screensAhead = 2;

  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_loadMoreIfNearEnd);
    _checkAfterLayout();
  }

  @override
  void didUpdateWidget(_ShelfGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkAfterLayout();
  }

  // Sem rolagem não há evento: se os filmes não enchem a tela, a
  // conferência depois do layout pede mais.
  void _checkAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadMoreIfNearEnd());

  void _loadMoreIfNearEnd() {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    if (position.extentAfter < position.viewportDimension * _screensAhead) {
      widget.onLoadMore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppThemeTokens>()!;
    final titles = widget.state.titles;
    final view = widget.view;
    return CustomScrollView(
      key: PageStorageKey(view.scrollKey),
      controller: _controller,
      slivers: [
        if (view.hint case final hint?)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacing.md,
                tokens.spacing.md,
                tokens.spacing.md,
                0,
              ),
              child: Text(
                hint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        StateFadeIn.sliver(
          sliver: SliverPadding(
            padding: PosterGrid.padding(tokens),
            sliver: SliverGrid.builder(
              gridDelegate: PosterGrid.delegate(tokens),
              itemCount: titles.length,
              itemBuilder: (_, index) => ListenableBuilder(
                key: ValueKey(titles[index].copy.titleId),
                listenable: view.heroListenable ?? const _NeverChanges(),
                builder: (context, _) => _ShelfPoster(
                  title: titles[index],
                  view: view,
                  withHero: view.withHero?.call() ?? true,
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _Footer(
            kind: widget.view.kind,
            cappedMessage: widget.view.cappedMessage,
            state: widget.state,
            onRetry: widget.onRetry,
          ),
        ),
      ],
    );
  }
}

class _ShelfPoster extends StatelessWidget {
  const _ShelfPoster({
    required this.title,
    required this.view,
    required this.withHero,
  });

  final ShelfTitle title;
  final ShelfTitlesView view;
  final bool withHero;

  @override
  Widget build(BuildContext context) {
    final copy = title.copy;
    // A cópia vencida não aparece como atual (decisão 013): sem o título e
    // o pôster velhos, até a renovação chegar pelo stream.
    final expired = title.isCopyExpired(DateTime.now().toUtc());
    final poster = switch (view.kind) {
      MediaKind.movies => _moviePoster(context, expired: expired),
      MediaKind.series => _seriesPoster(context, expired: expired),
    };
    final shownPoster = !withHero
        ? poster
        : switch (view.kind) {
            MediaKind.movies => PosterHero(
              movieId: copy.titleId,
              child: poster,
            ),
            MediaKind.series => SeriesPosterHero(
              seriesId: copy.titleId,
              child: poster,
            ),
          };
    final onLongPress = view.onLongPress;
    if (onLongPress == null) return shownPoster;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: view.longPressLabel ?? ''): () =>
            onLongPress(title),
      },
      child: GestureDetector(
        onLongPress: () => onLongPress(title),
        child: shownPoster,
      ),
    );
  }

  Widget _moviePoster(BuildContext context, {required bool expired}) {
    final copy = title.copy;
    final movie = Movie(
      id: copy.titleId,
      title: expired
          ? AppLocalizations.of(context).shelfMovieCopyUpdating
          : copy.title,
      posterPath: expired ? null : copy.posterPath,
    );
    return MoviePoster(
      movie: movie,
      onTap: () => _openDetails(context, preview: expired ? null : movie),
    );
  }

  Widget _seriesPoster(BuildContext context, {required bool expired}) {
    final copy = title.copy;
    final series = Series(
      id: copy.titleId,
      name: expired
          ? AppLocalizations.of(context).shelfSeriesCopyUpdating
          : copy.title,
      posterPath: expired ? null : copy.posterPath,
    );
    return SeriesPoster(
      series: series,
      onTap: () => _openDetails(context, preview: expired ? null : series),
    );
  }

  // Os Detalhes mostram o [preview] antes de o TMDB responder; a cópia
  // vencida não vai.
  void _openDetails(BuildContext context, {required Object? preview}) =>
      context.go(view.detailsPath(title.copy.titleId), extra: preview);
}

/// Um `Listenable` que nunca avisa, para a grade sem Hero condicional.
class _NeverChanges implements Listenable {
  const _NeverChanges();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.kind,
    required this.cappedMessage,
    required this.state,
    required this.onRetry,
  });

  final MediaKind kind;
  final String? cappedMessage;
  final ShelfTabReady state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing.lg),
      child: switch (state.nextPage) {
        NextPageFailed(:final failure) => Column(
          children: [
            _FooterText(l10n.shelfUpdateFailed),
            RetryButton.text(onPressed: onRetry, wait: retryWaitOf(failure)),
          ],
        ),
        NextPageLoading() => const Center(child: CircularProgressIndicator()),
        NextPageIdle() when state.capped => _FooterText(
          cappedMessage ??
              switch (kind) {
                MediaKind.movies => l10n.shelfMoviesCapped(
                  ShelfTabNotifier.maxLimit,
                ),
                MediaKind.series => l10n.shelfSeriesCapped(
                  ShelfTabNotifier.maxLimit,
                ),
              },
        ),
        NextPageIdle() => const SizedBox.shrink(),
      },
    );
  }
}

class _FooterText extends StatelessWidget {
  const _FooterText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
