import '../../../../core/paging/paged_result.dart';
import '../entities/series.dart';
import '../entities/series_category.dart';
import '../entities/series_details.dart';

/// Séries: listas paginadas e detalhes. As falhas são as de
/// `core/error/failures.dart`.
abstract interface class SeriesRepository {
  /// [page] começa em 1.
  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  });

  /// Detalhes da série [id], que é positivo. Série que o TMDB não tem é
  /// `NotFoundFailure`.
  Future<SeriesDetails> details(int id);
}
