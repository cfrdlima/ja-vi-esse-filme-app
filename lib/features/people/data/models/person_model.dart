import '../../../../core/details/tmdb_details_json.dart';
import '../../../../core/network/tmdb_json.dart';
import '../../../../core/network/tmdb_page.dart';
import '../../../movies/data/models/movie_model.dart';
import '../../../series/data/models/series_model.dart';
import '../../domain/entities/person.dart';

/// Resposta de `/person/{id}` com o `append_to_response`
/// `combined_credits,translations`, com parse defensivo ([TmdbJson]).
final class PersonModel {
  const PersonModel._(this._json, this._id);

  /// Lança [FormatException] sem `id`, porque a resposta não seria de pessoa.
  factory PersonModel.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! int) throw const FormatException('pessoa sem id');
    return PersonModel._(json, id);
  }

  static const _newsGenre = 10763;
  static const _talkGenre = 10767;

  static final _asThemselves = RegExp(
    r'^(self|himself|herself|themselves|ele mesmo|ela mesma)\b'
    r'|\(archive footage\)',
    caseSensitive: false,
  );

  final Map<String, Object?> _json;
  final int _id;

  Person toEntity() => Person(
    id: _id,
    name: TmdbJson.nonEmpty(_json['name']) ?? '',
    biography: _biography(),
    photoPath: TmdbJson.imagePath(_json['profile_path']),
    movieCredits: _credits(
      'movie',
      (item) => MovieModel.fromJson(item).toEntity(),
    ),
    seriesCredits: _credits(
      'tv',
      (item) => SeriesModel.fromJson(item).toEntity(),
    ),
  );

  // O TMDB não diz o idioma original da pessoa; o inglês é o que quase todas
  // têm quando falta o português.
  String _biography() =>
      _text(_json['biography']) ??
      _translatedBiography('pt') ??
      _translatedBiography('en') ??
      '';

  String? _translatedBiography(String language) {
    final translations = TmdbDetailsJson.objects(
      TmdbDetailsJson.field(_json['translations'], 'translations'),
    );
    for (final translation in translations) {
      if (translation['iso_639_1'] != language) continue;
      final biography = _text(
        TmdbDetailsJson.field(translation['data'], 'biography'),
      );
      if (biography != null) return biography;
    }
    return null;
  }

  static String? _text(Object? value) =>
      TmdbJson.nonEmpty(TmdbJson.nonEmpty(value)?.trim());

  // Do `crew`, só o que faz alguém ser conhecido por um título: dirigir um
  // filme ou criar uma série. Produzir,
  // roteirizar ou dirigir um episódio encheriam a página.
  static const _authorJobs = {'movie': 'Director', 'tv': 'Creator'};

  Iterable<Map<String, Object?>> _combined(String block) =>
      TmdbDetailsJson.objects(
        TmdbDetailsJson.field(_json['combined_credits'], block),
      );

  List<PersonCredit<T>> _credits<T>(
    String mediaType,
    T Function(Map<String, Object?> item) parseTitle,
  ) => parseTmdbItems([
    for (final item in [
      ..._combined('cast'),
      ..._combined(
        'crew',
      ).where((item) => item['job'] == _authorJobs[mediaType]),
    ])
      if (item['media_type'] == mediaType) item,
  ], (item) => _credit(item, parseTitle(item)));

  static PersonCredit<T> _credit<T>(Map<String, Object?> item, T title) =>
      PersonCredit(
        title: title,
        voteCount: switch (item['vote_count']) {
          final int count => count,
          _ => 0,
        },
        isAppearance: _isAppearance(item),
        isAuthorship: _authorJobs.containsValue(item['job']),
      );

  static bool _isAppearance(Map<String, Object?> item) {
    final genres = item['genre_ids'];
    if (genres is List<Object?> &&
        (genres.contains(_talkGenre) || genres.contains(_newsGenre))) {
      return true;
    }
    final character = TmdbJson.nonEmpty(item['character']);
    return character != null && _asThemselves.hasMatch(character);
  }
}
