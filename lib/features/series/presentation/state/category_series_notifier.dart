import '../../../../core/paging/paged_notifier.dart';
import '../../../../core/paging/paged_result.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_category.dart';
import '../../domain/repositories/series_repository.dart';

/// A lista paginada de uma [SeriesCategory] do Descobrir.
class CategorySeriesNotifier extends PagedNotifier<Series> {
  CategorySeriesNotifier({required this._repository, required this.category});

  final SeriesRepository _repository;
  final SeriesCategory category;

  @override
  int idOf(Series item) => item.id;

  @override
  Future<PagedResult<Series>> fetchPage(int page) =>
      _repository.byCategory(category, page: page);
}
