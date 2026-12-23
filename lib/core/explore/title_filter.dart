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

/// Do que o título fala. Na ordem alfabética dos nomes em português.
enum TitleTheme {
  anime,
  book,
  biography,
  wedding,
  dinosaurs,
  highSchool,
  space,
  sports,
  trueStory,
  dystopia,
  magic,
  musical,
  christmas,
  pirates,
  robots,
  heist,
  serialKiller,
  superheroes,
  vampires,
  timeTravel,
  zombies;

  /// Não cabe no "Sem desenhos".
  bool get onlyAnimation => this == anime;
}

/// O estúdio de um filme. Na ordem alfabética.
enum Studio {
  a24,
  disney,
  dreamworks,
  ghibli,
  illumination,
  marvel,
  paramount,
  pixar,
  sony,
  universal,
  warner;

  /// Não cabe no "Sem desenhos". A Disney faz dos dois e fica.
  bool get onlyAnimation => switch (this) {
    dreamworks || ghibli || illumination || pixar => true,
    _ => false,
  };
}

/// A emissora ou o serviço que lançou uma série. Na ordem alfabética.
enum Network {
  abc,
  appleTv,
  bbcOne,
  disneyPlus,
  fox,
  globo,
  hbo,
  nbc,
  netflix,
  primeVideo,
  tvn,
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
    this.theme,
    this.studio,
    this.network,
    this.streamings = const {},
    this.knownOnly = false,
    this.noAnimation = false,
  });

  final OriginCountry? country;
  final MinimumRating? rating;

  /// Só para os filmes: nas séries, o TMDB guarda a duração do episódio.
  final MovieRuntime? runtime;

  final Decade? decade;

  /// Só para os filmes: o TMDB não filtra as séries por ela.
  final MaximumAge? maximumAge;

  final TitleTheme? theme;

  /// Só para os filmes.
  final Studio? studio;

  /// Só para as séries.
  final Network? network;

  /// Os ids dos serviços de streaming; vazio é "em qualquer lugar".
  final Set<int> streamings;

  /// Só o que já tem votos bastantes no TMDB, com qualquer nota. Sem chip na
  /// tela: o sorteio liga, para "Qualquer nota" não dar um título sem votos.
  final bool knownOnly;

  /// Sem desenhos animados, de qualquer gênero: há quem não goste deles.
  final bool noAnimation;

  bool get isEmpty => this == const TitleFilter();

  TitleFilter withCountry(OriginCountry? country) =>
      _copyWith(country: (country,));

  TitleFilter withRating(MinimumRating? rating) => _copyWith(rating: (rating,));

  TitleFilter withRuntime(MovieRuntime? runtime) =>
      _copyWith(runtime: (runtime,));

  TitleFilter withDecade(Decade? decade) => _copyWith(decade: (decade,));

  TitleFilter withMaximumAge(MaximumAge? maximumAge) =>
      _copyWith(maximumAge: (maximumAge,));

  TitleFilter withTheme(TitleTheme? theme) => _copyWith(theme: (theme,));

  TitleFilter withStudio(Studio? studio) => _copyWith(studio: (studio,));

  TitleFilter withNetwork(Network? network) => _copyWith(network: (network,));

  TitleFilter withStreamings(Set<int> streamings) =>
      _copyWith(streamings: streamings);

  /// O que segue a pessoa na troca entre filmes e séries: os serviços que
  /// ela assina e o "Sem desenhos", que é gosto dela. Os outros filtros não
  /// valem nos dois tipos.
  TitleFilter get sharedByKinds =>
      TitleFilter(streamings: streamings, noAnimation: noAnimation);

  /// Ligado, tira o tema e o estúdio que só têm desenhos: juntos, não sobraria
  /// nada.
  TitleFilter withNoAnimation(bool noAnimation) => _copyWith(
    noAnimation: noAnimation,
    theme: noAnimation && (theme?.onlyAnimation ?? false) ? (null,) : null,
    studio: noAnimation && (studio?.onlyAnimation ?? false) ? (null,) : null,
  );

  // Um ponto só de cópia, para um filtro novo não sumir numa das trocas. O
  // registro separa "não mexer" (`null`) de "limpar" (`(null,)`).
  TitleFilter _copyWith({
    (OriginCountry?,)? country,
    (MinimumRating?,)? rating,
    (MovieRuntime?,)? runtime,
    (Decade?,)? decade,
    (MaximumAge?,)? maximumAge,
    (TitleTheme?,)? theme,
    (Studio?,)? studio,
    (Network?,)? network,
    Set<int>? streamings,
    bool? noAnimation,
  }) => TitleFilter(
    country: country == null ? this.country : country.$1,
    rating: rating == null ? this.rating : rating.$1,
    runtime: runtime == null ? this.runtime : runtime.$1,
    decade: decade == null ? this.decade : decade.$1,
    maximumAge: maximumAge == null ? this.maximumAge : maximumAge.$1,
    theme: theme == null ? this.theme : theme.$1,
    studio: studio == null ? this.studio : studio.$1,
    network: network == null ? this.network : network.$1,
    streamings: streamings ?? this.streamings,
    knownOnly: knownOnly,
    noAnimation: noAnimation ?? this.noAnimation,
  );

  @override
  bool operator ==(Object other) =>
      other is TitleFilter &&
      other.country == country &&
      other.rating == rating &&
      other.runtime == runtime &&
      other.decade == decade &&
      other.maximumAge == maximumAge &&
      other.theme == theme &&
      other.studio == studio &&
      other.network == network &&
      other.knownOnly == knownOnly &&
      other.noAnimation == noAnimation &&
      other.streamings.length == streamings.length &&
      other.streamings.containsAll(streamings);

  @override
  int get hashCode => Object.hash(
    country,
    rating,
    runtime,
    decade,
    maximumAge,
    theme,
    studio,
    network,
    knownOnly,
    noAnimation,
    Object.hashAllUnordered(streamings),
  );
}
