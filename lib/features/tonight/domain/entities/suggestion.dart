/// Um filme ou uma série sorteados. É o mesmo desenho para os dois, e quem
/// sorteia sabe qual dos dois pediu (decisão 026).
final class Suggestion {
  const Suggestion({
    required this.id,
    required this.title,
    this.posterPath,
    this.date,
    this.voteAverage = 0,
  });

  final int id;
  final String title;
  final String? posterPath;

  /// A estreia; nula quando o TMDB não informa.
  final DateTime? date;

  /// Nota média de 0 a 10.
  final double voteAverage;

  /// Sem data não dá para saber, e quem sorteia não quer arriscar.
  bool isReleasedBy(DateTime now) => switch (date) {
    final date? => !date.isAfter(now),
    null => false,
  };
}
