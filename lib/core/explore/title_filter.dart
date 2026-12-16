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
  const TitleFilter({this.country, this.rating});

  final OriginCountry? country;
  final MinimumRating? rating;

  bool get isEmpty => country == null && rating == null;

  TitleFilter withCountry(OriginCountry? country) =>
      TitleFilter(country: country, rating: rating);

  TitleFilter withRating(MinimumRating? rating) =>
      TitleFilter(country: country, rating: rating);

  @override
  bool operator ==(Object other) =>
      other is TitleFilter &&
      other.country == country &&
      other.rating == rating;

  @override
  int get hashCode => Object.hash(country, rating);
}
