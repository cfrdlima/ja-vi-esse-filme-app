import '../../../../core/error/failures.dart';
import '../../../movies/domain/repositories/movie_repository.dart';
import '../../domain/entities/title_copy.dart';
import '../../domain/repositories/title_copy_source.dart';

/// A cópia atual de um filme a partir dos detalhes do TMDB, pelo
/// [MovieRepository] que os Detalhes já usam.
class TmdbMovieCopySource implements TitleCopySource {
  TmdbMovieCopySource({required this._movies});

  final MovieRepository _movies;

  @override
  Future<TitleCopy> fetchCopy(int movieId) async {
    final details = await _movies.details(movieId);
    // Sem título, o `TitleCopy` lançaria `ArgumentError`, que é bug, e não
    // um dado ruim do TMDB.
    if (!TitleCopy.canCopy(titleId: movieId, title: details.title)) {
      throw const UnexpectedFailure('detalhes do TMDB sem título');
    }
    return TitleCopy(
      titleId: movieId,
      title: details.title,
      posterPath: details.posterPath,
    );
  }
}
