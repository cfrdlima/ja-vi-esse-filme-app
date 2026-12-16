import '../../../../core/explore/explore_notifier.dart';
import '../../../../core/paging/paged_result.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_genre.dart';
import '../../domain/repositories/series_repository.dart';

/// A lista paginada de um gênero de séries, com os filtros.
class ExploreSeriesNotifier extends ExploreNotifier<Series> {
  ExploreSeriesNotifier({required this._repository, required this.genre});

  final SeriesRepository _repository;

  /// `null` é "Todos os gêneros".
  final SeriesGenre? genre;

  @override
  int idOf(Series item) => item.id;

  @override
  Future<PagedResult<Series>> fetchPage(int page) =>
      _repository.explore(genre, filter, page: page);
}
