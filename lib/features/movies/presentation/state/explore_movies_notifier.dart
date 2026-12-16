import '../../../../core/paging/paged_notifier.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_genre.dart';
import '../../domain/entities/movie_page.dart';
import '../../domain/repositories/movie_repository.dart';

/// A lista paginada de um gênero de filmes.
class ExploreMoviesNotifier extends PagedNotifier<Movie> {
  ExploreMoviesNotifier({required this._repository, required this.genre});

  final MovieRepository _repository;
  final MovieGenre genre;

  @override
  int idOf(Movie item) => item.id;

  @override
  Future<MoviePage> fetchPage(int page) =>
      _repository.explore(genre, page: page);
}
