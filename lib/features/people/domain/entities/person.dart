import '../../../movies/domain/entities/movie.dart';
import '../../../series/domain/entities/series.dart';

/// Teto dos títulos de cada tipo na página da pessoa.
const maxPersonTitles = 30;

/// Um título em que a pessoa atuou, ou que ela dirigiu ou criou.
final class PersonCredit<T> {
  const PersonCredit({
    required this.title,
    this.voteCount = 0,
    this.isAppearance = false,
    this.isAuthorship = false,
  });

  final T title;

  /// Quantas pessoas deram nota ao título: a medida de quão conhecido ele é.
  final int voteCount;

  /// Entrevista, telejornal, imagem de arquivo ou a pessoa como ela mesma, e
  /// não um papel.
  final bool isAppearance;

  /// A pessoa dirigiu ou criou o título, e não atuou nele.
  final bool isAuthorship;
}

/// Pessoa do elenco ou da direção, com os filmes e as séries que a página dela mostra.
final class Person {
  factory Person({
    required int id,
    required String name,
    String biography = '',
    String? photoPath,
    List<PersonCredit<Movie>> movieCredits = const [],
    List<PersonCredit<Series>> seriesCredits = const [],
  }) {
    // Quem nunca teve um papel (apresentador, jornalista) ficaria com a
    // página vazia; nesse caso, as participações são o que há para mostrar.
    final hasRole = [
      ...movieCredits,
      ...seriesCredits,
    ].any((credit) => !credit.isAppearance && !credit.isAuthorship);
    return Person._(
      id: id,
      name: name,
      biography: biography,
      photoPath: photoPath,
      movies: _bestKnown(
        movieCredits,
        onlyRoles: hasRole,
        idOf: (movie) => movie.id,
      ),
      series: _bestKnown(
        seriesCredits,
        onlyRoles: hasRole,
        idOf: (series) => series.id,
      ),
    );
  }

  const Person._({
    required this.id,
    required this.name,
    required this.biography,
    required this.photoPath,
    required this.movies,
    required this.series,
  });

  final int id;
  final String name;

  /// Vazia quando o TMDB não tem nenhuma.
  final String biography;

  /// Caminho da foto no TMDB, ou `null` quando não há foto.
  final String? photoPath;

  /// Os mais conhecidos primeiro, sem repetidos.
  final List<Movie> movies;
  final List<Series> series;

  static List<T> _bestKnown<T>(
    List<PersonCredit<T>> credits, {
    required bool onlyRoles,
    required int Function(T title) idOf,
  }) {
    final entries = [
      for (final entry in credits.indexed)
        if (!onlyRoles || !entry.$2.isAppearance) entry,
    ];
    // O `sort` do Dart não é estável, por isso o índice desempata.
    entries.sort((a, b) {
      final byVotes = b.$2.voteCount.compareTo(a.$2.voteCount);
      return byVotes != 0 ? byVotes : a.$1.compareTo(b.$1);
    });
    final seen = <int>{};
    return List.unmodifiable(
      entries
          .map((entry) => entry.$2.title)
          .where((title) => seen.add(idOf(title)))
          .take(maxPersonTitles),
    );
  }
}
