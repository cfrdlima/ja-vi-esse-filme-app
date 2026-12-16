import '../../../../core/paging/paged_notifier.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_category.dart';
import '../../domain/entities/movie_page.dart';
import '../../domain/repositories/movie_repository.dart';

/// A lista paginada de uma [MovieCategory] da Descobrir.
class CategoryMoviesNotifier extends PagedNotifier<Movie> {
  CategoryMoviesNotifier({required this._repository, required this.category});

  final MovieRepository _repository;
  final MovieCategory category;

  @override
  int idOf(Movie item) => item.id;

  @override
  Future<MoviePage> fetchPage(int page) =>
      _repository.byCategory(category, page: page);
}
