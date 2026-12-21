import '../../../../core/explore/title_filter.dart';
import '../repositories/movie_repository.dart';

/// Se a duração do filme é mesmo a escolhida. O filtro do TMDB deixa passar
/// filmes de 2 horas num pedido de até 90 minutos; a dos Detalhes é a que a
/// pessoa vai ver.
final class FitsRuntime {
  const FitsRuntime(this._movies);

  final MovieRepository _movies;

  /// As falhas são as do `MovieRepository.details`.
  Future<bool> call(int movieId, MovieRuntime? runtime) async {
    if (runtime == null) return true;
    final actual = (await _movies.details(movieId)).runtime;
    return actual != null && runtime.includes(actual);
  }
}
