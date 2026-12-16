import '../../../movies/domain/repositories/movie_repository.dart';
import '../../domain/entities/title_copy.dart';
import '../../domain/repositories/title_copy_source.dart';
import 'title_details_copy.dart';

/// A cópia atual de um filme a partir dos detalhes do TMDB, pelo
/// [MovieRepository] que os Detalhes já usam.
class TmdbMovieCopySource implements TitleCopySource {
  TmdbMovieCopySource({required this._movies});

  final MovieRepository _movies;

  @override
  Future<TitleCopy> fetchCopy(int titleId) async =>
      copyFromDetails(titleId, await _movies.details(titleId));
}
