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

/// A duração de um filme, em minutos.
enum MovieRuntime {
  upTo90(_feature, 90),
  upTo120(_feature, 120),
  over120(121, null);

  const MovieRuntime(this.atLeast, this.atMost);

  /// O menor longa-metragem. Abaixo dele ficam os curtas e os filmes sem
  /// duração no TMDB, que vêm com zero.
  static const _feature = 40;

  final int atLeast;

  /// Nulo é sem limite.
  final int? atMost;

  bool includes(Duration runtime) {
    final atMost = this.atMost;
    return runtime.inMinutes >= atLeast &&
        (atMost == null || runtime.inMinutes <= atMost);
  }
}

/// O que a pessoa escolheu para estreitar a grade de um gênero. `null` é
/// "qualquer um".
final class TitleFilter {
  const TitleFilter({
    this.country,
    this.rating,
    this.runtime,
    this.streamings = const {},
  });

  final OriginCountry? country;
  final MinimumRating? rating;

  /// Só para os filmes: nas séries, o TMDB guarda a duração do episódio.
  final MovieRuntime? runtime;

  /// Os ids dos serviços de streaming; vazio é "em qualquer lugar".
  final Set<int> streamings;

  bool get isEmpty =>
      country == null &&
      rating == null &&
      runtime == null &&
      streamings.isEmpty;

  TitleFilter withCountry(OriginCountry? country) =>
      _copyWith(country: (country,));

  TitleFilter withRating(MinimumRating? rating) => _copyWith(rating: (rating,));

  TitleFilter withRuntime(MovieRuntime? runtime) =>
      _copyWith(runtime: (runtime,));

  TitleFilter withStreamings(Set<int> streamings) =>
      _copyWith(streamings: streamings);

  // Um ponto só de cópia, para um filtro novo não sumir numa das trocas. O
  // registro separa "não mexer" (`null`) de "limpar" (`(null,)`).
  TitleFilter _copyWith({
    (OriginCountry?,)? country,
    (MinimumRating?,)? rating,
    (MovieRuntime?,)? runtime,
    Set<int>? streamings,
  }) => TitleFilter(
    country: country == null ? this.country : country.$1,
    rating: rating == null ? this.rating : rating.$1,
    runtime: runtime == null ? this.runtime : runtime.$1,
    streamings: streamings ?? this.streamings,
  );

  @override
  bool operator ==(Object other) =>
      other is TitleFilter &&
      other.country == country &&
      other.rating == rating &&
      other.runtime == runtime &&
      other.streamings.length == streamings.length &&
      other.streamings.containsAll(streamings);

  @override
  int get hashCode => Object.hash(
    country,
    rating,
    runtime,
    Object.hashAllUnordered(streamings),
  );
}
