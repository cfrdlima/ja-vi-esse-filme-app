import '../network/tmdb_json.dart';
import 'age_rating.dart';
import 'cast_member.dart';
import 'trailer.dart';
import 'watch_options.dart';

/// Parse defensivo do que `/movie/{id}` e `/tv/{id}` têm em comum, com as
/// traduções e os vídeos anexados.
abstract final class TmdbDetailsJson {
  static String overview(Map<String, Object?> json) =>
      TmdbJson.nonEmpty(json['overview']) ?? _originalOverview(json) ?? '';

  static List<String> genres(Map<String, Object?> json) => [
    for (final genre in objects(json['genres']))
      ?TmdbJson.nonEmpty(genre['name']),
  ];

  static List<Trailer> trailers(Map<String, Object?> json) => [
    for (final video in objects(field(json['videos'], 'results')))
      ?_trailer(video),
  ];

  /// As fotos de divulgação, as mais votadas primeiro, como o TMDB manda. As
  /// que têm texto são capas em algum idioma, e ficam de fora.
  static List<String> photos(Map<String, Object?> json) => {
    for (final image in objects(field(json['images'], 'backdrops')))
      if (image['iso_639_1'] == null) ?TmdbJson.imagePath(image['file_path']),
  }.toList();

  /// Os serviços no Brasil. O TMDB os recebe do JustWatch, e a tela precisa
  /// dar o crédito (decisão 027).
  static WatchOptions watchOptions(Map<String, Object?> json) {
    final brazil = field(field(json['watch/providers'], 'results'), 'BR');
    List<WatchProvider> providers(String offer) => [
      for (final provider in objects(field(brazil, offer)))
        ?_watchProvider(provider),
    ];
    return WatchOptions(
      subscription: _withoutAdVariants(providers('flatrate')),
      free: _withoutAdVariants([...providers('free'), ...providers('ads')]),
      rentOrBuy: _withoutAdVariants([
        ...providers('rent'),
        ...providers('buy'),
      ]),
    );
  }

  /// Os serviços da lista [json], na ordem dela, sem os planos com anúncios
  /// que repetem o serviço principal.
  static List<WatchProvider> watchProviders(Object? json) => _withoutAdVariants(
    [for (final provider in objects(json)) ?_watchProvider(provider)],
  );

  static const _theatricalRelease = 3;

  /// A classificação indicativa do filme no Brasil, ou `null` sem ela.
  ///
  /// Cada lançamento tem a sua. Vale a do cinema; sem ela, a mais restritiva
  /// dos outros, para não indicar uma idade menor que a devida.
  static AgeRating? movieAgeRating(Map<String, Object?> json) {
    final releases = [
      for (final result in _brazilResults(json['release_dates']))
        ...objects(result['release_dates']),
    ];
    List<AgeRating> ratings(Iterable<Map<String, Object?>> releases) => [
      for (final release in releases) ?_ageRating(release['certification']),
    ];
    return _strictest(
          ratings(
            releases.where((release) => release['type'] == _theatricalRelease),
          ),
        ) ??
        _strictest(ratings(releases));
  }

  /// A classificação indicativa da série no Brasil, ou `null` sem ela.
  static AgeRating? seriesAgeRating(Map<String, Object?> json) => _strictest([
    for (final result in _brazilResults(json['content_ratings']))
      ?_ageRating(result['rating']),
  ]);

  static Iterable<Map<String, Object?>> _brazilResults(Object? json) => objects(
    field(json, 'results'),
  ).where((result) => result['iso_3166_1'] == 'BR');

  static AgeRating? _strictest(Iterable<AgeRating> ratings) => ratings.isEmpty
      ? null
      : ratings.reduce((a, b) => a.minimumAge >= b.minimumAge ? a : b);

  // O "A" na frente é a autoclassificação da distribuidora ("A12"). Para
  // quem vai assistir, a idade é a mesma.
  static AgeRating? _ageRating(Object? value) =>
      switch (TmdbJson.nonEmpty(value)?.trim()) {
        'L' || 'AL' => AgeRating.everyone,
        '6' || 'A6' => AgeRating.from6,
        '10' || 'A10' => AgeRating.from10,
        '12' || 'A12' => AgeRating.from12,
        '14' || 'A14' => AgeRating.from14,
        '16' || 'A16' => AgeRating.from16,
        '18' || 'A18' => AgeRating.from18,
        _ => null,
      };

  static const _adVariantSuffix = ' with Ads';

  // O TMDB manda o plano com anúncios como outro serviço, com o nome em
  // inglês ("Netflix Standard with Ads"). Ao lado do serviço principal, ele
  // só repete a informação.
  static List<WatchProvider> _withoutAdVariants(List<WatchProvider> providers) {
    bool repeatsMainService(WatchProvider variant) {
      if (!variant.name.endsWith(_adVariantSuffix)) return false;
      return providers.any(
        (main) =>
            !main.name.endsWith(_adVariantSuffix) &&
            variant.name.startsWith('${main.name} '),
      );
    }

    return [
      for (final provider in providers)
        if (!repeatsMainService(provider)) provider,
    ];
  }

  static WatchProvider? _watchProvider(Map<String, Object?> json) {
    final id = json['provider_id'];
    final name = TmdbJson.nonEmpty(json['provider_name']);
    if (id is! int || name == null) return null;
    return WatchProvider(
      id: id,
      name: name,
      logoPath: TmdbJson.imagePath(json['logo_path']),
    );
  }

  // Sem tradução em pt-BR, o `overview` vem vazio; a do idioma original vem
  // nas traduções anexadas (decisão 008).
  static String? _originalOverview(Map<String, Object?> json) {
    final language = TmdbJson.nonEmpty(json['original_language']);
    if (language == null) return null;
    final translations = objects(field(json['translations'], 'translations'));
    for (final translation in translations) {
      if (translation['iso_639_1'] != language) continue;
      final overview = TmdbJson.nonEmpty(
        field(translation['data'], 'overview'),
      );
      if (overview != null) return overview;
    }
    return null;
  }

  /// O elenco de [credits], na ordem de crédito. O personagem vem num campo
  /// diferente nos filmes e nas séries, por isso o [characterOf].
  ///
  /// Quem vem sem `order` fica no fim. O `sort` do Dart não é estável, por
  /// isso o índice original desempata.
  static List<CastMember> cast(
    Object? credits, {
    required Object? Function(Map<String, Object?> person) characterOf,
  }) {
    final items = objects(field(credits, 'cast'));
    final entries = [
      for (final (index, item) in items.indexed)
        if (_castMember(item, characterOf(item)) case final member?)
          (
            order: switch (item['order']) {
              final int value => value,
              _ => null,
            },
            index: index,
            member: member,
          ),
    ];
    entries.sort(
      (a, b) => switch ((a.order, b.order)) {
        (final x?, final y?) when x != y => x.compareTo(y),
        (_?, null) => -1,
        (null, _?) => 1,
        _ => a.index.compareTo(b.index),
      },
    );
    return [for (final entry in entries) entry.member];
  }

  // Pessoa sem id ou sem nome não tem como ser mostrada nem identificada.
  static CastMember? _castMember(Map<String, Object?> json, Object? character) {
    final id = json['id'];
    final name = TmdbJson.nonEmpty(json['name']);
    if (id is! int || name == null) return null;
    return CastMember(
      id: id,
      name: name,
      character: TmdbJson.nonEmpty(character) ?? '',
      profilePath: TmdbJson.imagePath(json['profile_path']),
    );
  }

  // Só o YouTube tem URL montada e validada (decisão 009); bastidores,
  // clipes e afins não são trailer.
  static Trailer? _trailer(Map<String, Object?> json) {
    if (json['site'] != 'YouTube') return null;
    final kind = switch (json['type']) {
      'Trailer' => TrailerKind.trailer,
      'Teaser' => TrailerKind.teaser,
      _ => null,
    };
    final key = json['key'];
    if (kind == null || key is! String) return null;
    try {
      return Trailer(
        key: key,
        name: TmdbJson.nonEmpty(json['name']) ?? '',
        kind: kind,
        official: json['official'] == true,
        language: TmdbJson.nonEmpty(json['iso_639_1']) ?? '',
        country: TmdbJson.nonEmpty(json['iso_3166_1']) ?? '',
      );
    } on FormatException {
      return null;
    }
  }

  static Object? field(Object? json, String key) =>
      json is Map<String, Object?> ? json[key] : null;

  static Iterable<Map<String, Object?>> objects(Object? list) =>
      list is List<Object?> ? list.whereType<Map<String, Object?>>() : const [];
}
