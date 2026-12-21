import 'package:ja_vi_esse_filme/core/details/cast_member.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/season.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';
import 'package:ja_vi_esse_filme/features/series/domain/repositories/series_repository.dart';

/// Responde na hora com uma página única de [series], como o
/// `StubMovieRepository`.
class StubSeriesRepository implements SeriesRepository {
  StubSeriesRepository({
    this.series = const [],
    this.recommended = const [],
    this.cast = const [],
    this.seasons = const [],
  });

  final List<Series> series;

  /// As recomendadas de toda série.
  final List<Series> recommended;

  /// O elenco de todo título.
  final List<CastMember> cast;

  /// As temporadas de toda série.
  final List<SeasonSummary> seasons;

  /// O filtro de cada pedido ao [explore], na ordem.
  final exploredFilters = <TitleFilter>[];

  @override
  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  }) async => _page;

  @override
  Future<PagedResult<Series>> search(
    SearchQuery query, {
    required int page,
  }) async => _page;

  @override
  Future<SeriesDetails> details(int id) async => SeriesDetails(
    id: id,
    title: 'Série $id',
    overview: '',
    recommendations: recommended,
    cast: cast,
    seasons: seasons,
  );

  @override
  Future<Season> season(int seriesId, int number) async =>
      Season(number: number, name: 'Temporada $number', episodes: const []);

  @override
  Future<PagedResult<Series>> explore(
    SeriesGenre? genre,
    TitleFilter filter, {
    required int page,
  }) async {
    exploredFilters.add(filter);
    return _page;
  }

  PagedResult<Series> get _page =>
      PagedResult(items: series, page: 1, totalPages: 1);
}
