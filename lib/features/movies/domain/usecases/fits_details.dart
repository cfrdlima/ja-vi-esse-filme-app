import '../../../../core/details/age_rating.dart';
import '../../../../core/explore/title_filter.dart';
import '../repositories/movie_repository.dart';

/// Se a duração e a classificação do filme são mesmo as escolhidas. O filtro
/// do TMDB deixa passar filmes de 2 horas num pedido de até 90 minutos; vale o
/// que a pessoa vai ver nos Detalhes.
final class FitsDetails {
  const FitsDetails(this._movies);

  final MovieRepository _movies;

  /// As falhas são as do `MovieRepository.details`.
  Future<bool> call(int movieId, TitleFilter filter) async {
    final TitleFilter(:runtime, :maximumAge) = filter;
    if (runtime == null && maximumAge == null) return true;
    final actual = await _movies.details(movieId);
    return _fitsRuntime(runtime, actual.runtime) &&
        _fitsAge(maximumAge, actual.ageRating);
  }

  static bool _fitsRuntime(MovieRuntime? chosen, Duration? actual) =>
      chosen == null || (actual != null && chosen.includes(actual));

  static bool _fitsAge(MaximumAge? chosen, AgeRating? actual) =>
      chosen == null || (actual != null && actual.minimumAge <= chosen.years);
}
