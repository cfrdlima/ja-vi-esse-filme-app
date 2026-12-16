import '../../../../core/details/watch_options.dart';

/// Os serviços de streaming que existem no Brasil.
abstract interface class StreamingServicesRepository {
  /// Sem repetição, os de mais destaque primeiro.
  Future<List<WatchProvider>> available();
}
