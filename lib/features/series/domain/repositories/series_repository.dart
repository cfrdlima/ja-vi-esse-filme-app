import '../../../../core/explore/title_filter.dart';
import '../../../../core/paging/paged_result.dart';
import '../../../../core/search/search_query.dart';
import '../entities/season.dart';
import '../entities/series.dart';
import '../entities/series_category.dart';
import '../entities/series_details.dart';
import '../entities/series_genre.dart';

/// Séries: listas paginadas e detalhes. As falhas são as de
/// `core/error/failures.dart`.
abstract interface class SeriesRepository {
  /// [page] começa em 1.
  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  });

  /// Séries cujo nome (traduzido, original ou alternativo) bate com [query],
  /// sem séries adultas. [page] começa em 1.
  Future<PagedResult<Series>> search(SearchQuery query, {required int page});

  /// Os títulos do [genre] (`null` é todos) que cabem no [filter], do mais
  /// popular ao menos, sem conteúdo adulto. [page] começa em 1.
  Future<PagedResult<Series>> explore(
    SeriesGenre? genre,
    TitleFilter filter, {
    required int page,
  });

  /// Detalhes da série [id], que é positivo. Série que o TMDB não tem é
  /// `NotFoundFailure`.
  Future<SeriesDetails> details(int id);

  /// A temporada [number] (a partir de 0, que são os especiais) da série
  /// [seriesId], com os episódios.
  Future<Season> season(int seriesId, int number);
}
