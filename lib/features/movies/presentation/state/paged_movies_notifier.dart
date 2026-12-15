import '../../../../core/paging/paged_notifier.dart';
import '../../domain/entities/movie.dart';

/// Uma lista paginada de filmes. A subclasse diz de onde vem cada página.
abstract class PagedMoviesNotifier extends PagedNotifier<Movie> {
  @override
  int idOf(Movie item) => item.id;
}
