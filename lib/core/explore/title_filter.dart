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

/// A década de estreia.
enum Decade {
  twentyTwenties(2020),
  twentyTens(2010),
  twoThousands(2000),
  nineties(1990),
  eighties(1980),
  older(null);

  const Decade(this.firstYear);

  /// Nulo é antes de todas as outras.
  final int? firstYear;

  int get lastYear => (firstYear ?? 1970) + 9;
}

/// A classificação indicativa do Brasil mais alta que a pessoa aceita. Os 18
/// anos não entram: é o mesmo que não filtrar.
enum MaximumAge {
  everyone(0),
  ten(10),
  twelve(12),
  fourteen(14),
  sixteen(16);

  const MaximumAge(this.years);

  /// Zero no Livre.
  final int years;
}

/// O que a pessoa escolheu para estreitar a grade de um gênero. `null` é
/// "qualquer um".
final class TitleFilter {
  const TitleFilter({
    this.country,
    this.rating,
    this.runtime,
    this.decade,
    this.maximumAge,
    this.streamings = const {},
  });

  final OriginCountry? country;
  final MinimumRating? rating;

  /// Só para os filmes: nas séries, o TMDB guarda a duração do episódio.
  final MovieRuntime? runtime;

  final Decade? decade;

  /// Só para os filmes: o TMDB não filtra as séries por ela.
  final MaximumAge? maximumAge;

  /// Os ids dos serviços de streaming; vazio é "em qualquer lugar".
  final Set<int> streamings;

  bool get isEmpty => this == const TitleFilter();

  TitleFilter withCountry(OriginCountry? country) =>
      _copyWith(country: (country,));

  TitleFilter withRating(MinimumRating? rating) => _copyWith(rating: (rating,));

  TitleFilter withRuntime(MovieRuntime? runtime) =>
      _copyWith(runtime: (runtime,));

  TitleFilter withDecade(Decade? decade) => _copyWith(decade: (decade,));

  TitleFilter withMaximumAge(MaximumAge? maximumAge) =>
      _copyWith(maximumAge: (maximumAge,));

  TitleFilter withStreamings(Set<int> streamings) =>
      _copyWith(streamings: streamings);

  // Um ponto só de cópia, para um filtro novo não sumir numa das trocas. O
  // registro separa "não mexer" (`null`) de "limpar" (`(null,)`).
  TitleFilter _copyWith({
    (OriginCountry?,)? country,
    (MinimumRating?,)? rating,
    (MovieRuntime?,)? runtime,
    (Decade?,)? decade,
    (MaximumAge?,)? maximumAge,
    Set<int>? streamings,
  }) => TitleFilter(
    country: country == null ? this.country : country.$1,
    rating: rating == null ? this.rating : rating.$1,
    runtime: runtime == null ? this.runtime : runtime.$1,
    decade: decade == null ? this.decade : decade.$1,
    maximumAge: maximumAge == null ? this.maximumAge : maximumAge.$1,
    streamings: streamings ?? this.streamings,
  );

  @override
  bool operator ==(Object other) =>
      other is TitleFilter &&
      other.country == country &&
      other.rating == rating &&
      other.runtime == runtime &&
      other.decade == decade &&
      other.maximumAge == maximumAge &&
      other.streamings.length == streamings.length &&
      other.streamings.containsAll(streamings);

  @override
  int get hashCode => Object.hash(
    country,
    rating,
    runtime,
    decade,
    maximumAge,
    Object.hashAllUnordered(streamings),
  );
}
