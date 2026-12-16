import '../../../../core/explore/explore_notifier.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_genre.dart';
import '../../domain/entities/movie_page.dart';
import '../../domain/repositories/movie_repository.dart';

/// A lista paginada de um gênero de filmes, com os filtros.
class ExploreMoviesNotifier extends ExploreNotifier<Movie> {
  ExploreMoviesNotifier({required this._repository, required this.genre});

  final MovieRepository _repository;

  /// `null` é "Todos os gêneros".
  final MovieGenre? genre;

  @override
  int idOf(Movie item) => item.id;

  @override
  Future<MoviePage> fetchPage(int page) =>
      _repository.explore(genre, filter, page: page);
}
