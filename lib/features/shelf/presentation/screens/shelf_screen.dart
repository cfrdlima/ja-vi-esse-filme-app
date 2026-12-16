import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/failure_message.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/media_kind_selector.dart';
import '../../../../core/widgets/poster_grid.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/state/session_notifier.dart';
import '../../../auth/presentation/state/session_state.dart';
import '../../../auth/presentation/widgets/google_sign_in_button.dart';
import '../../domain/entities/shelf_mark.dart';
import '../widgets/movie_lists_tab.dart';
import '../widgets/shelf_tab.dart';
import '../widgets/shelf_tab_bar.dart';

/// A aba Estante (override `estante.md`): sem conta, o convite para entrar;
/// com conta, o seletor de filmes ou séries e as abas Já vi, Quero ver, Favoritos e Listas
/// (decisões 019 e 026). Lê do contexto o `SessionNotifier`, o
/// `MovieListsRepository`, o `AuthRepository` e os pares
/// `ByMediaKind<ShelfRepository>` e `ByMediaKind<TitleCopySource>`.
class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = Text(l10n.shelfTitle);
    return switch (context.watch<SessionNotifier>().state) {
      SessionSignedOut() ||
      SessionSigningIn() ||
      SessionSignInFailed() => Scaffold(
        appBar: AppBar(title: title),
        body: const _SignInInvite(),
      ),
      // As abas nascem com a conta e morrem quando a saída começa, antes do
      // `closeStreams()`: nenhum stream nem renovação da Estante sobrevive à
      // limpeza do cache (decisão 010).
      SessionLoading() ||
      SessionSignedIn() ||
      SessionDeleteAccountFailed() => _ShelfTabs(title: title),
      SessionSigningOut() || SessionUnsyncedSignOut() => Scaffold(
        appBar: AppBar(title: title),
        body: PosterGridSkeleton(label: l10n.profileSigningOut),
      ),
      // Como na saída: a limpeza no fim da exclusão fecha os streams.
      SessionDeletingAccount() => Scaffold(
        appBar: AppBar(title: title),
        body: PosterGridSkeleton(label: l10n.profileDeletingAccount),
      ),
      SessionSignOutFailed() => Scaffold(
        appBar: AppBar(title: title),
        body: const _SignOutFailed(),
      ),
    };
  }
}

class _ShelfTabs extends StatefulWidget {
  const _ShelfTabs({required this.title});

  final Widget title;

  @override
  State<_ShelfTabs> createState() => _ShelfTabsState();
}

class _ShelfTabsState extends State<_ShelfTabs> {
  MediaKind _kind = MediaKind.movies;
  int _firstTab = 0;

  // O seletor passa de um tipo para o outro sem perder o foco do leitor de
  // tela nem a animação, como no Descobrir.
  final _selectorKey = GlobalKey();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: widget.title),
    body: DefaultTabController(
      // Um controller por tipo: com o `length` mudando no mesmo, a
      // `TabBarView` desmontada seguiria ouvindo a animação dele, com uma
      // exceção por quadro. Também só deixa um tipo vivo por vez.
      key: ValueKey(_kind),
      initialIndex: _firstTab,
      length: switch (_kind) {
        MediaKind.movies => ShelfMark.values.length + 1,
        // Sem as Listas, que são só de filmes (decisão 026).
        MediaKind.series => ShelfMark.values.length,
      },
      // Com o "Remover animações", a aba troca de uma vez; `null` é a
      // duração padrão do Material.
      animationDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : null,
      child: Column(
        children: [
          Builder(
            builder: (context) => MediaKindSelector(
              key: _selectorKey,
              selected: _kind,
              onSelected: (kind) =>
                  _select(kind, DefaultTabController.of(context).index),
            ),
          ),
          ShelfTabBar(kind: _kind),
          Expanded(
            child: TabBarView(
              children: [
                for (final (index, mark) in ShelfMark.values.indexed)
                  ShelfTab(kind: _kind, mark: mark, index: index),
                if (_kind == MediaKind.movies) const MovieListsTab(),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  // A aba continua a mesma na troca. Só as Listas não têm par nas séries, e
  // aí volta à primeira, em vez de parar na última marca.
  void _select(MediaKind kind, int currentTab) => setState(() {
    _firstTab = currentTab < ShelfMark.values.length ? currentTab : 0;
    _kind = kind;
  });
}

class _SignInInvite extends StatelessWidget {
  const _SignInInvite();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionNotifier>();
    final state = session.state;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.video_library_outlined,
                size: theme.iconTheme.size,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.md),
            Text(
              l10n.shelfSignInBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.lg),
            if (state case SessionSignInFailed(:final failure)) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  failureMessage(l10n, failure),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
              SizedBox(height: spacing.md),
            ],
            if (state is SessionSigningIn)
              const GoogleSignInButton.loading()
            else
              GoogleSignInButton(onPressed: () => unawaited(session.signIn())),
          ],
        ),
      ),
    );
  }
}

/// A saída falhou depois de fechar a Estante: as abas não voltam, porque
/// reabririam o Firestore no cache que ficou. O Perfil tem o "tentar de
/// novo" da saída.
class _SignOutFailed extends StatelessWidget {
  const _SignOutFailed();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StateMessage(
      message: l10n.shelfSignOutFailed,
      action: FilledButton(
        onPressed: () => context.go(AppRoutes.profile),
        child: Text(l10n.shelfGoToProfile),
      ),
    );
  }
}
