import '../../../../core/paging/paged_notifier.dart';
import '../../../../core/paging/paged_result.dart';
import '../../../../core/search/search_query.dart';
import '../../../movies/domain/entities/movie.dart';
import '../../../movies/domain/repositories/movie_repository.dart';
import '../../../series/domain/entities/series.dart';
import '../../../series/domain/repositories/series_repository.dart';

/// Os resultados paginados de um termo de busca, de filmes ou de séries.
sealed class SearchResultsNotifier<T> extends PagedNotifier<T> {
  SearchResultsNotifier({required this.query});

  final SearchQuery query;
}

final class MovieSearchResultsNotifier extends SearchResultsNotifier<Movie> {
  MovieSearchResultsNotifier({required this._repository, required super.query});

  final MovieRepository _repository;

  @override
  int idOf(Movie item) => item.id;

  @override
  Future<PagedResult<Movie>> fetchPage(int page) =>
      _repository.search(query, page: page);
}

final class SeriesSearchResultsNotifier extends SearchResultsNotifier<Series> {
  SeriesSearchResultsNotifier({
    required this._repository,
    required super.query,
  });

  final SeriesRepository _repository;

  @override
  int idOf(Series item) => item.id;

  @override
  Future<PagedResult<Series>> fetchPage(int page) =>
      _repository.search(query, page: page);
}
