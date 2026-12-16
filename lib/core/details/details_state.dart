import '../error/failures.dart';

/// Estado da tela de detalhes de um filme, de uma série ou de uma pessoa. A
/// tela faz `switch` exaustivo nele.
sealed class DetailsState<D> {
  const DetailsState();
}

final class DetailsLoading<D> extends DetailsState<D> {
  const DetailsLoading();
}

/// O TMDB não tem o título, ou o id da rota não é de título nenhum. Tentar de
/// novo daria o mesmo resultado.
final class DetailsNotFound<D> extends DetailsState<D> {
  const DetailsNotFound();
}

final class DetailsError<D> extends DetailsState<D> {
  const DetailsError(this.failure);

  final Failure failure;
}

final class DetailsLoaded<D> extends DetailsState<D> {
  const DetailsLoaded(this.details);

  final D details;
}
