/// Uma temporada na fileira dos Detalhes da série.
final class SeasonSummary {
  const SeasonSummary({
    required this.number,
    required this.name,
    required this.episodeCount,
    this.posterPath,
  });

  /// O TMDB guarda os especiais na temporada 0.
  static const specialsNumber = 0;

  final int number;

  /// Vazio quando o TMDB não informa.
  final String name;
  final int episodeCount;
  final String? posterPath;

  bool get isSpecials => number == specialsNumber;

  /// As temporadas na ordem em que se assiste, com os especiais no fim. A
  /// temporada anunciada, ainda sem episódios, fica de fora: não há o que abrir.
  static List<SeasonSummary> inViewingOrder(List<SeasonSummary> seasons) {
    final shown = [
      for (final season in seasons)
        if (season.episodeCount > 0) season,
    ];
    shown.sort(
      (a, b) => a.isSpecials == b.isSpecials
          ? a.number.compareTo(b.number)
          : (a.isSpecials ? 1 : -1),
    );
    return List.unmodifiable(shown);
  }
}

/// Uma temporada com os episódios dela.
final class Season {
  Season({
    required this.number,
    required this.name,
    required List<Episode> episodes,
  }) : episodes = List.unmodifiable(episodes);

  final int number;

  /// Vazio quando o TMDB não informa.
  final String name;

  /// Na ordem do TMDB.
  final List<Episode> episodes;
}

final class Episode {
  const Episode({
    required this.number,
    required this.name,
    this.overview = '',
    this.airDate,
    this.runtime,
  });

  final int number;

  /// Vazio quando o TMDB não informa.
  final String name;
  final String overview;
  final DateTime? airDate;

  /// `null` quando o TMDB não informa a duração.
  final Duration? runtime;
}
