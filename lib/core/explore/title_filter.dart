/// Os países oferecidos no filtro: o Brasil primeiro e os outros na ordem
/// alfabética dos nomes em português.
enum OriginCountry {
  brazil,
  germany,
  argentina,
  southKorea,
  spain,
  unitedStates,
  france,
  india,
  italy,
  japan,
  mexico,
  portugal,
  unitedKingdom,
  turkey,
}

/// A nota mínima no TMDB, de 0 a 10.
enum MinimumRating {
  six(6),
  seven(7),
  eight(8);

  const MinimumRating(this.value);

  final int value;
}

/// O que a pessoa escolheu para estreitar a grade de um gênero. `null` é
/// "qualquer um".
final class TitleFilter {
  const TitleFilter({this.country, this.rating, this.streamings = const {}});

  final OriginCountry? country;
  final MinimumRating? rating;

  /// Os ids dos serviços de streaming; vazio é "em qualquer lugar".
  final Set<int> streamings;

  bool get isEmpty => country == null && rating == null && streamings.isEmpty;

  TitleFilter withCountry(OriginCountry? country) =>
      _copyWith(country: (country,));

  TitleFilter withRating(MinimumRating? rating) => _copyWith(rating: (rating,));

  TitleFilter withStreamings(Set<int> streamings) =>
      _copyWith(streamings: streamings);

  // Um ponto só de cópia, para um filtro novo não sumir numa das trocas. O
  // registro separa "não mexer" (`null`) de "limpar" (`(null,)`).
  TitleFilter _copyWith({
    (OriginCountry?,)? country,
    (MinimumRating?,)? rating,
    Set<int>? streamings,
  }) => TitleFilter(
    country: country == null ? this.country : country.$1,
    rating: rating == null ? this.rating : rating.$1,
    streamings: streamings ?? this.streamings,
  );

  @override
  bool operator ==(Object other) =>
      other is TitleFilter &&
      other.country == country &&
      other.rating == rating &&
      other.streamings.length == streamings.length &&
      other.streamings.containsAll(streamings);

  @override
  int get hashCode =>
      Object.hash(country, rating, Object.hashAllUnordered(streamings));
}
