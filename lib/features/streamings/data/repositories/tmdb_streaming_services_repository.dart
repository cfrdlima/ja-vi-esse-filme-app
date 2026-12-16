import '../../../../core/details/tmdb_details_json.dart';
import '../../../../core/details/watch_options.dart';
import '../../../../core/network/tmdb_client.dart';
import '../../domain/repositories/streaming_services_repository.dart';

/// O TMDB tem uma lista para os filmes e outra para as séries, quase iguais.
/// A escolha é uma só, então as duas viram uma.
class TmdbStreamingServicesRepository implements StreamingServicesRepository {
  TmdbStreamingServicesRepository({required this._client});

  final TmdbClient _client;

  static const _region = 'BR';

  @override
  Future<List<WatchProvider>> available() async {
    final lists = await Future.wait([_results('movie'), _results('tv')]);
    final results = lists.expand((list) => list).indexed.toList()
      // O `sort` do Dart não é estável: o índice original desempata.
      ..sort((a, b) {
        final byPriority = _priority(a.$2).compareTo(_priority(b.$2));
        return byPriority != 0 ? byPriority : a.$1.compareTo(b.$1);
      });
    final seen = <int>{};
    return [
      for (final service in TmdbDetailsJson.watchProviders([
        for (final (_, result) in results) result,
      ]))
        if (seen.add(service.id)) service,
    ];
  }

  Future<Iterable<Map<String, Object?>>> _results(String kind) async {
    final json = await _client.get(
      'watch/providers/$kind',
      query: {'watch_region': _region},
    );
    return TmdbDetailsJson.objects(json['results']);
  }

  /// O destaque no Brasil: quanto menor, mais conhecido. Sem ele, o fim.
  static int _priority(Map<String, Object?> json) =>
      switch (TmdbDetailsJson.field(json['display_priorities'], _region)) {
        final int priority => priority,
        _ => 1 << 30,
      };
}
