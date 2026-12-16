import 'movie.dart';

/// Os filmes de uma coleção (ex.: todos os "Harry Potter"), na ordem de
/// lançamento. Os que ainda não têm data ficam no fim.
final class MovieSaga {
  MovieSaga({required List<Movie> movies}) : movies = _inReleaseOrder(movies);

  final List<Movie> movies;

  static List<Movie> _inReleaseOrder(List<Movie> movies) {
    final seen = <int>{};
    final entries = [
      for (final entry in movies.indexed)
        if (seen.add(entry.$2.id)) entry,
    ];
    // O `sort` do Dart não é estável, por isso o índice desempata.
    entries.sort(
      (a, b) => switch ((a.$2.releaseDate, b.$2.releaseDate)) {
        (final x?, final y?) when x != y => x.compareTo(y),
        (_?, null) => -1,
        (null, _?) => 1,
        _ => a.$1.compareTo(b.$1),
      },
    );
    return List.unmodifiable(entries.map((entry) => entry.$2));
  }
}
