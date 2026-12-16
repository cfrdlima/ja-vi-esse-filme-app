import '../../../../core/paging/paged_notifier.dart';
import '../../../../core/paging/paged_result.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_genre.dart';
import '../../domain/repositories/series_repository.dart';

/// A lista paginada de um gênero de séries.
class ExploreSeriesNotifier extends PagedNotifier<Series> {
  ExploreSeriesNotifier({required this._repository, required this.genre});

  final SeriesRepository _repository;
  final SeriesGenre genre;

  @override
  int idOf(Series item) => item.id;

  @override
  Future<PagedResult<Series>> fetchPage(int page) =>
      _repository.explore(genre, page: page);
}
