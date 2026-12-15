import '../../../../core/network/tmdb_client.dart';
import '../../../../core/network/tmdb_page.dart';
import '../../../../core/paging/paged_result.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_category.dart';
import '../models/series_model.dart';

/// Séries do TMDB. O [TmdbClient] já converte status e erros de rede em
/// falhas tipadas; aqui só o JSON vira entidade.
class SeriesRemoteDataSource {
  SeriesRemoteDataSource({required this._client});

  final TmdbClient _client;

  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  }) async {
    final json = await _client.get(_pathOf(category), query: {'page': '$page'});
    return parseTmdbPage(json, (item) => SeriesModel.fromJson(item).toEntity());
  }

  String _pathOf(SeriesCategory category) => switch (category) {
    SeriesCategory.trending => 'trending/tv/week',
    SeriesCategory.onTheAir => 'tv/on_the_air',
    SeriesCategory.topRated => 'tv/top_rated',
  };
}
