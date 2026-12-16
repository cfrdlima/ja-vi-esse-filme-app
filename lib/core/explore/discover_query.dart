import 'title_filter.dart';

/// Com menos votos que isto, a nota do TMDB diz pouco: um voto 10 sozinho
/// passaria por "8 ou mais".
const _minimumVotes = 50;

/// Os parâmetros do `/discover/movie` e do `/discover/tv`: os mais populares
/// primeiro, só com o que couber no [filter]. Sem [genreId], todos os gêneros.
Map<String, String> discoverQuery(
  TitleFilter filter, {
  required int? genreId,
  required int page,
}) => {
  if (genreId != null) 'with_genres': '$genreId',
  if (filter.country case final country?)
    'with_origin_country': _codeOf(country),
  if (filter.rating case final rating?) ...{
    'vote_average.gte': '${rating.value}',
    'vote_count.gte': '$_minimumVotes',
  },
  if (filter.runtime case final runtime?) ...{
    'with_runtime.gte': '${runtime.atLeast}',
    if (runtime.atMost case final atMost?) 'with_runtime.lte': '$atMost',
  },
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
