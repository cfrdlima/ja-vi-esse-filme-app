import '../../../../core/explore/title_filter.dart';
import '../../../../core/paging/paged_result.dart';
import '../../../../core/search/search_query.dart';
import '../../domain/entities/season.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_category.dart';
import '../../domain/entities/series_details.dart';
import '../../domain/entities/series_genre.dart';
import '../../domain/repositories/series_repository.dart';
import '../datasources/series_remote_data_source.dart';

class TmdbSeriesRepository implements SeriesRepository {
  TmdbSeriesRepository({required this._remote});

  final SeriesRemoteDataSource _remote;

  @override
  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  }) {
    _checkPage(page);
    return _remote.byCategory(category, page: page);
  }

  @override
  Future<PagedResult<Series>> search(SearchQuery query, {required int page}) {
    _checkPage(page);
    return _remote.search(query, page: page);
  }

  @override
  Future<SeriesDetails> details(int id) {
    // Todo id do TMDB é positivo; pedir outro é bug do app.
    if (id < 1) throw RangeError.range(id, 1, null, 'id');
    return _remote.details(id);
  }

  @override
  Future<Season> season(int seriesId, int number) {
    if (seriesId < 1) throw RangeError.range(seriesId, 1, null, 'seriesId');
    if (number < 0) throw RangeError.range(number, 0, null, 'number');
    return _remote.season(seriesId, number);
  }

  @override
  Future<PagedResult<Series>> explore(
    SeriesGenre? genre,
    TitleFilter filter, {
    required int page,
  }) {
    _checkPage(page);
    return _remote.explore(genre, filter, page: page);
  }

  // O TMDB responderia 400 a uma página inválida; pedir isso é bug do app.
  void _checkPage(int page) {
    if (page < 1) throw RangeError.range(page, 1, null, 'page');
  }
}
