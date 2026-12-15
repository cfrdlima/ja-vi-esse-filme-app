import '../../../../core/paging/paged_categories_notifier.dart';
import '../../domain/entities/movie_category.dart';
import '../../domain/repositories/movie_repository.dart';
import 'category_movies_notifier.dart';

/// Os filmes do Descobrir, uma lista por [MovieCategory].
class DiscoverNotifier
    extends PagedCategoriesNotifier<MovieCategory, CategoryMoviesNotifier> {
  DiscoverNotifier({required this._repository}) : super(MovieCategory.trending);

  final MovieRepository _repository;

  @override
  CategoryMoviesNotifier createList(MovieCategory category) =>
      CategoryMoviesNotifier(repository: _repository, category: category);
}
