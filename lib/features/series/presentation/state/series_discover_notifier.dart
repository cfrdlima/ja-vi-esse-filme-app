import '../../../../core/paging/paged_categories_notifier.dart';
import '../../domain/entities/series_category.dart';
import '../../domain/repositories/series_repository.dart';
import 'category_series_notifier.dart';

/// As séries do Descobrir, uma lista por [SeriesCategory].
class SeriesDiscoverNotifier
    extends PagedCategoriesNotifier<SeriesCategory, CategorySeriesNotifier> {
  SeriesDiscoverNotifier({required this._repository})
    : super(SeriesCategory.trending);

  final SeriesRepository _repository;

  @override
  CategorySeriesNotifier createList(SeriesCategory category) =>
      CategorySeriesNotifier(repository: _repository, category: category);
}
