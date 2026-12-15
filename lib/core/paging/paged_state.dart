import '../error/failures.dart';

/// Estado de uma lista paginada. A tela faz `switch` exaustivo nele.
sealed class PagedState<T> {
  const PagedState();
}

final class PagedLoading<T> extends PagedState<T> {
  const PagedLoading();
}

final class PagedEmpty<T> extends PagedState<T> {
  const PagedEmpty();
}

/// A primeira página falhou; não há nada para mostrar.
final class PagedError<T> extends PagedState<T> {
  const PagedError(this.failure);

  final Failure failure;
}

final class PagedLoaded<T> extends PagedState<T> {
  const PagedLoaded({
    required this.items,
    required this.page,
    required this.hasMore,
    this.nextPage = const NextPageIdle(),
  });

  final List<T> items;

  /// Última página já carregada.
  final int page;
  final bool hasMore;
  final NextPageStatus nextPage;

  PagedLoaded<T> withNextPage(NextPageStatus status) => PagedLoaded<T>(
    items: items,
    page: page,
    hasMore: hasMore,
    nextPage: status,
  );
}

/// Situação do pedido da próxima página, mostrada no rodapé da grade.
sealed class NextPageStatus {
  const NextPageStatus();
}

final class NextPageIdle extends NextPageStatus {
  const NextPageIdle();
}

final class NextPageLoading extends NextPageStatus {
  const NextPageLoading();
}

/// Guarda a falha para o rodapé respeitar o `retryAfter` de um 429.
final class NextPageFailed extends NextPageStatus {
  const NextPageFailed(this.failure);

  final Failure failure;
}
