import '../../../../core/paging/paged_result.dart';
import '../entities/series.dart';
import '../entities/series_category.dart';

/// Séries em listas paginadas. As falhas são as de `core/error/failures.dart`.
abstract interface class SeriesRepository {
  /// [page] começa em 1.
  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  });
}
