import '../media/media_kind.dart';
import 'title_filter.dart';

/// Com menos votos que isto, a nota do TMDB diz pouco: um voto 10 sozinho
/// passaria por "8 ou mais".
const _minimumVotes = 50;

/// Os parâmetros do `/discover/movie` e do `/discover/tv`: os mais populares
/// primeiro, só com o que couber no [filter]. Sem [genreId], todos os gêneros.
Map<String, String> discoverQuery(
  TitleFilter filter, {
  required MediaKind kind,
  required int? genreId,
  required int page,
}) => {
  if (genreId != null) 'with_genres': '$genreId',
  // A Animação tem o mesmo id nos filmes e nas séries.
  if (filter.noAnimation) 'without_genres': '16',
  if (filter.country case final country?)
    'with_origin_country': _codeOf(country),
  if (filter.rating case final rating?) 'vote_average.gte': '${rating.value}',
  if (filter.rating != null || filter.knownOnly)
    'vote_count.gte': '$_minimumVotes',
  if (filter.runtime case final runtime?) ...{
    'with_runtime.gte': '${runtime.atLeast}',
    if (runtime.atMost case final atMost?) 'with_runtime.lte': '$atMost',
  },
  if (filter.decade case final decade?) ...{
    if (decade.firstYear case final year?)
      '${_dateField(kind)}.gte': '$year-01-01',
    '${_dateField(kind)}.lte': '${decade.lastYear}-12-31',
  },
  if (filter.maximumAge case final age?) ...{
    'certification_country': 'BR',
    'certification.lte': age == MaximumAge.everyone ? 'L' : '${age.years}',
  },
  if (filter.theme case final theme?) 'with_keywords': '${_keywordOf(theme)}',
  if (filter.studio case final studio?)
    'with_companies': '${_companyOf(studio)}',
  if (filter.network case final network?)
    'with_networks': '${_networkOf(network)}',
  if (filter.streamings.isNotEmpty) ...{
    // O `|` é "qualquer um destes". Em ordem, para o mesmo filtro dar sempre
    // o mesmo pedido.
    'with_watch_providers': (filter.streamings.toList()..sort()).join('|'),
    'watch_region': 'BR',
    // Quem assina não quer ver o que só dá para alugar ou comprar.
    'with_watch_monetization_types': 'flatrate|free|ads',
  },
  'sort_by': 'popularity.desc',
  'page': '$page',
  // Explícito, como na busca: o app é para 13+.
  'include_adult': 'false',
};

/// A estreia tem um nome em cada tipo.
String _dateField(MediaKind kind) => switch (kind) {
  MediaKind.movies => 'primary_release_date',
  MediaKind.series => 'first_air_date',
};

/// ISO 3166-1, como o TMDB pede.
String _codeOf(OriginCountry country) => switch (country) {
  OriginCountry.brazil => 'BR',
  OriginCountry.germany => 'DE',
  OriginCountry.argentina => 'AR',
  OriginCountry.southKorea => 'KR',
  OriginCountry.spain => 'ES',
  OriginCountry.unitedStates => 'US',
  OriginCountry.france => 'FR',
  OriginCountry.india => 'IN',
  OriginCountry.italy => 'IT',
  OriginCountry.japan => 'JP',
  OriginCountry.mexico => 'MX',
  OriginCountry.portugal => 'PT',
  OriginCountry.unitedKingdom => 'GB',
  OriginCountry.turkey => 'TR',
};

// Números do TMDB, conferidos no app pelo que cada um traz (sessão 060).

/// A palavra-chave do TMDB.
int _keywordOf(TitleTheme value) => switch (value) {
  TitleTheme.anime => 210024,
  TitleTheme.book => 818,
  TitleTheme.biography => 5565,
  TitleTheme.wedding => 13027,
  TitleTheme.dinosaurs => 12616,
  TitleTheme.highSchool => 6270,
  TitleTheme.space => 9882,
  TitleTheme.sports => 6075,
  TitleTheme.trueStory => 9672,
  TitleTheme.dystopia => 4565,
  TitleTheme.magic => 2343,
  TitleTheme.musical => 4344,
  TitleTheme.christmas => 207317,
  TitleTheme.pirates => 12988,
  TitleTheme.robots => 14544,
  TitleTheme.heist => 10051,
  TitleTheme.serialKiller => 10714,
  TitleTheme.superheroes => 9715,
  TitleTheme.vampires => 3133,
  TitleTheme.timeTravel => 4379,
  TitleTheme.zombies => 12377,
};

/// A produtora do TMDB.
int _companyOf(Studio value) => switch (value) {
  Studio.a24 => 41077,
  Studio.disney => 2,
  Studio.dreamworks => 521,
  Studio.ghibli => 10342,
  Studio.illumination => 6704,
  Studio.marvel => 420,
  Studio.paramount => 4,
  Studio.pixar => 3,
  Studio.sony => 5,
  Studio.universal => 33,
  Studio.warner => 174,
};

/// A emissora do TMDB.
int _networkOf(Network value) => switch (value) {
  Network.abc => 2,
  Network.appleTv => 2552,
  Network.bbcOne => 4,
  Network.disneyPlus => 2739,
  Network.fox => 19,
  Network.globo => 3290,
  Network.hbo => 49,
  Network.nbc => 6,
  Network.netflix => 213,
  Network.primeVideo => 1024,
  Network.tvn => 866,
};
