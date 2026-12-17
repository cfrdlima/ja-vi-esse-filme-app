import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../error/failures.dart';
import '../error/retry_wait.dart';
import '../l10n/failure_message.dart';
import '../paging/paged_notifier.dart';
import '../paging/paged_state.dart';
import '../theme/app_theme_tokens.dart';
import 'poster_grid.dart';
import 'retry_button.dart';
import 'state_fade_in.dart';
import 'state_message.dart';

/// Os 4 estados de uma lista paginada em grade, com paginação infinita. O
/// vazio muda de tela para tela e vem em [empty].
class PagedGridView<T> extends StatelessWidget {
  const PagedGridView({
    required this.notifier,
    required this.empty,
    required this.loadingLabel,
    required this.itemBuilder,
    this.scrollKey,
    this.header,
    super.key,
  });

  final PagedNotifier<T> notifier;

  /// Chave do `PageStorage` em que a rolagem da grade fica guardada. Sem ela,
  /// a rolagem só vive enquanto a grade estiver montada.
  final String? scrollKey;

  /// Rola junto com a grade e os outros estados. Sem ele, o que houver acima
  /// fica por conta da tela.
  final Widget? header;

  final Widget empty;

  /// O que o leitor de tela anuncia enquanto a primeira página carrega.
  final String loadingLabel;

  /// A célula de um item, com uma `key` própria.
  final Widget Function(T item) itemBuilder;

  @override
  Widget build(BuildContext context) => switch (notifier.state) {
    PagedLoading() => _UnderHeader(
      header: header,
      state: _GridlessState.loading,
      child: PosterGridSkeleton(label: loadingLabel),
    ),
    PagedEmpty() => _UnderHeader(
      header: header,
      state: _GridlessState.empty,
      child: empty,
    ),
    PagedError(:final failure) => _UnderHeader(
      header: header,
      state: _GridlessState.error,
      child: _ErrorView(failure: failure, onRetry: notifier.load),
    ),
    final PagedLoaded<T> state => PosterGridWidthGuard(
      child: _PagedGrid<T>(
        scrollKey: scrollKey,
        header: header,
        state: state,
        onLoadMore: notifier.loadMore,
        onRetryNextPage: notifier.retryNextPage,
        itemBuilder: itemBuilder,
      ),
    ),
  };
}

enum _GridlessState { loading, empty, error }

/// Um estado sem grade abaixo do [header], que rola junto. O [child] ocupa a
/// altura da tela inteira, para nunca ficar espremido.
class _UnderHeader extends StatelessWidget {
  const _UnderHeader({
    required this.header,
    required this.state,
    required this.child,
  });

  final Widget? header;

  /// Dá a cada estado a sua entrada: sem ela, a troca de um para outro
  /// reaproveitaria a entrada já terminada do anterior.
  final _GridlessState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    // O cabeçalho continua parado: só o estado abaixo dele entra.
    final child = StateFadeIn(key: ValueKey(state), child: this.child);
    if (header == null) return child;
    return LayoutBuilder(
      builder: (_, constraints) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            header,
            SizedBox(height: constraints.maxHeight, child: child),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StateMessage(
    message: failureMessage(AppLocalizations.of(context), failure),
    action: RetryButton.filled(onPressed: onRetry, wait: retryWaitOf(failure)),
  );
}

class _PagedGrid<T> extends StatefulWidget {
  const _PagedGrid({
    required this.scrollKey,
    required this.header,
    required this.state,
    required this.onLoadMore,
    required this.onRetryNextPage,
    required this.itemBuilder,
  });

  final String? scrollKey;
  final Widget? header;
  final PagedLoaded<T> state;
  final VoidCallback onLoadMore;
  final VoidCallback onRetryNextPage;
  final Widget Function(T item) itemBuilder;

  @override
  State<_PagedGrid<T>> createState() => _PagedGridState<T>();
}

class _PagedGridState<T> extends State<_PagedGrid<T>> {
  // Pede a próxima página quando faltam cerca de 2 telas para o fim
  // (override `descobrir.md`). O notifier ignora pedidos repetidos e, depois
  // de uma falha, espera o "Tentar de novo".
  static const _screensAhead = 2;

  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_loadMoreIfNearEnd);
    _checkAfterLayout();
  }

  @override
  void didUpdateWidget(_PagedGrid<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkAfterLayout();
  }

  // Sem rolagem não há evento: se a página não encheu a tela (tablet,
  // página só com repetidos), a conferência depois do layout pede a próxima.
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
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final items = widget.state.items;
    return CustomScrollView(
      key: switch (widget.scrollKey) {
        final key? => PageStorageKey(key),
        null => null,
      },
      // Arrastar a grade tira o teclado da frente dos pôsteres.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      controller: _controller,
      slivers: [
        if (widget.header case final header?) SliverToBoxAdapter(child: header),
        StateFadeIn.sliver(
          sliver: SliverPadding(
            padding: PosterGrid.padding(tokens),
            sliver: SliverGrid.builder(
              gridDelegate: PosterGrid.delegate(tokens),
              itemCount: items.length,
              itemBuilder: (_, index) => widget.itemBuilder(items[index]),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _NextPageFooter(
            status: widget.state.nextPage,
            onRetry: widget.onRetryNextPage,
          ),
        ),
      ],
    );
  }
}

class _NextPageFooter extends StatelessWidget {
  const _NextPageFooter({required this.status, required this.onRetry});

  final NextPageStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Padding(
      // Com um botão flutuante na tela, ela reserva o espaço dele no padding.
      padding: EdgeInsets.only(
        bottom: spacing.lg + MediaQuery.paddingOf(context).bottom,
      ),
      child: switch (status) {
        NextPageIdle() => const SizedBox.shrink(),
        NextPageLoading() => const Center(child: CircularProgressIndicator()),
        NextPageFailed(:final failure) => Column(
          children: [
            Text(
              l10n.loadMoreFailed,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            RetryButton.text(onPressed: onRetry, wait: retryWaitOf(failure)),
          ],
        ),
      },
    );
  }
}
