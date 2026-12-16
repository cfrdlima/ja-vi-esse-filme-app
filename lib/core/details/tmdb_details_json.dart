import '../network/tmdb_json.dart';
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
