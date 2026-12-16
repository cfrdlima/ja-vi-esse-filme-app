import '../../../../core/error/failures.dart';
import '../../../../core/paging/paged_notifier.dart';
import '../../../../core/paging/paged_result.dart';
import '../../../../core/search/search_query.dart';
import '../../../movies/domain/entities/movie.dart';
import '../../../movies/domain/repositories/movie_repository.dart';
import '../../../people/domain/entities/person_summary.dart';
import '../../../series/domain/entities/series.dart';
import '../../../series/domain/repositories/series_repository.dart';

typedef PeopleSearch = Future<List<PersonSummary>> Function(SearchQuery query);

/// Os resultados paginados de um termo de busca, de filmes ou de séries, com as
/// pessoas de mesmo nome.
///
/// As pessoas chegam junto da primeira página: depois dela, a faixa empurraria
/// a grade debaixo do dedo.
sealed class SearchResultsNotifier<T> extends PagedNotifier<T> {
  SearchResultsNotifier({required this.query, required this._searchPeople});

  /// O quanto os títulos esperam por elas.
  static const peopleWait = Duration(seconds: 3);

  final SearchQuery query;
  final PeopleSearch _searchPeople;

  List<PersonSummary> _people = const [];
  List<PersonSummary> get people => _people;

  RateLimitFailure? _peopleRateLimit;

  /// O 429 das pessoas, que os títulos não mostram, mas vale para o próximo
  /// termo.
  RateLimitFailure? get peopleRateLimit => _peopleRateLimit;

  Future<PagedResult<T>> fetchTitles(int page);

  @override
  Future<PagedResult<T>> fetchPage(int page) async {
    if (page > 1) return fetchTitles(page);
    final peopleSearch = _peopleOrFailure();
    final titles = await fetchTitles(page);
    final (people, failure) = await peopleSearch;
    // Sem títulos, dizer "nada encontrado" seria falso: podia haver alguém.
    if (titles.items.isEmpty && failure != null) throw failure;
    _people = people;
    _peopleRateLimit = failure is RateLimitFailure ? failure : null;
    return titles;
  }

  Future<(List<PersonSummary>, Failure?)> _peopleOrFailure() async {
    try {
      final people = await _searchPeople(
        query,
      ).timeout(peopleWait, onTimeout: () => throw const NetworkFailure());
      return (people, null);
    } on Failure catch (failure) {
      return (const <PersonSummary>[], failure);
    } on Exception {
      return (
        const <PersonSummary>[],
        const UnexpectedFailure('exceção fora das falhas tipadas'),
      );
    }
  }
}

final class MovieSearchResultsNotifier extends SearchResultsNotifier<Movie> {
  MovieSearchResultsNotifier({
    required this._repository,
    required super.searchPeople,
    required super.query,
  });

  final MovieRepository _repository;

  @override
  int idOf(Movie item) => item.id;

  @override
  Future<PagedResult<Movie>> fetchTitles(int page) =>
      _repository.search(query, page: page);
}

final class SeriesSearchResultsNotifier extends SearchResultsNotifier<Series> {
  SeriesSearchResultsNotifier({
    required this._repository,
    required super.searchPeople,
    required super.query,
  });

  final SeriesRepository _repository;

  @override
  int idOf(Series item) => item.id;

  @override
  Future<PagedResult<Series>> fetchTitles(int page) =>
      _repository.search(query, page: page);
}
