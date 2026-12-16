import '../../../../core/details/watch_options.dart';
import '../../../../core/error/failures.dart';

/// Estado da lista de serviços. A tela faz `switch` exaustivo nele.
sealed class StreamingServicesState {
  const StreamingServicesState();
}

final class StreamingServicesLoading extends StreamingServicesState {
  const StreamingServicesLoading();
}

final class StreamingServicesError extends StreamingServicesState {
  const StreamingServicesError(this.failure);

  final Failure failure;
}

final class StreamingServicesLoaded extends StreamingServicesState {
  const StreamingServicesLoaded(this.services);

  final List<WatchProvider> services;
}
