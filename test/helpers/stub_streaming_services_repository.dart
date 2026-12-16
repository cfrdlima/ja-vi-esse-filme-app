import 'package:ja_vi_esse_filme/core/details/watch_options.dart';
import 'package:ja_vi_esse_filme/features/streamings/domain/repositories/streaming_services_repository.dart';

/// Responde na hora, para os testes de navegação.
class StubStreamingServicesRepository implements StreamingServicesRepository {
  @override
  Future<List<WatchProvider>> available() async => const [
    WatchProvider(id: 8, name: 'Netflix'),
    WatchProvider(id: 119, name: 'Amazon Prime Video'),
  ];
}
