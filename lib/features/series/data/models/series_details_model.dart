import '../../../../core/details/tmdb_details_json.dart';
import '../../../../core/network/tmdb_json.dart';
import '../../domain/entities/series_details.dart';

/// Resposta de `/tv/{id}` com
/// `append_to_response=aggregate_credits,translations,videos`, com parse
/// defensivo ([TmdbJson]).
final class SeriesDetailsModel {
  const SeriesDetailsModel._(this._json, this._id);

  /// Lança [FormatException] sem `id`, porque a resposta não seria de série.
  factory SeriesDetailsModel.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! int) throw const FormatException('detalhes sem id');
    return SeriesDetailsModel._(json, id);
  }

  final Map<String, Object?> _json;
  final int _id;

  SeriesDetails toEntity() => SeriesDetails(
    id: _id,
    title:
        TmdbJson.nonEmpty(_json['name']) ??
        TmdbJson.nonEmpty(_json['original_name']) ??
        '',
    overview: TmdbDetailsJson.overview(_json),
    posterPath: TmdbJson.imagePath(_json['poster_path']),
    firstAirDate: TmdbJson.date(_json['first_air_date']),
    seasonCount: switch (_json['number_of_seasons']) {
      final int count when count > 0 => count,
      _ => null,
    },
    voteAverage: TmdbJson.voteAverage(_json['vote_average']),
    genres: TmdbDetailsJson.genres(_json),
    cast: TmdbDetailsJson.cast(
      _json['aggregate_credits'],
      characterOf: _mainCharacter,
    ),
    trailers: TmdbDetailsJson.trailers(_json),
  );

  // O `aggregate_credits` junta os papéis da pessoa na série toda; a tela
  // mostra só o de mais episódios. No empate, vale o primeiro do TMDB.
  static String? _mainCharacter(Map<String, Object?> person) {
    String? main;
    var mainEpisodes = -1;
    for (final role in TmdbDetailsJson.objects(person['roles'])) {
      final character = TmdbJson.nonEmpty(role['character']);
      final episodes = switch (role['episode_count']) {
        final int count => count,
        _ => 0,
      };
      if (character == null || episodes <= mainEpisodes) continue;
      main = character;
      mainEpisodes = episodes;
    }
    return main;
  }
}
