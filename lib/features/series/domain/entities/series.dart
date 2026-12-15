/// Série como o app a mostra em listas. Não conhece o JSON do TMDB.
final class Series {
  const Series({
    required this.id,
    required this.name,
    this.posterPath,
    this.firstAirDate,
    this.voteAverage = 0,
  });

  /// O TMDB numera filmes e séries à parte: o mesmo id pode ser dos dois.
  final int id;
  final String name;

  /// Caminho relativo do TMDB (ex.: `/abc.jpg`); nulo quando não há pôster.
  final String? posterPath;

  /// Estreia do primeiro episódio; nula quando o TMDB não informa.
  final DateTime? firstAirDate;

  /// Nota média de 0 a 10.
  final double voteAverage;

  @override
  bool operator ==(Object other) =>
      other is Series &&
      other.id == id &&
      other.name == name &&
      other.posterPath == posterPath &&
      other.firstAirDate == firstAirDate &&
      other.voteAverage == voteAverage;

  @override
  int get hashCode =>
      Object.hash(id, name, posterPath, firstAirDate, voteAverage);
}
