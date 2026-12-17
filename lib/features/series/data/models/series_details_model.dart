import '../../../../core/details/tmdb_details_json.dart';
import '../../../../core/network/tmdb_json.dart';
import '../../../../core/network/tmdb_page.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_details.dart';
import 'season_model.dart';
import 'series_model.dart';

/// Resposta de `/tv/{id}` com o `append_to_response`
/// `aggregate_credits,translations,videos,watch/providers,content_ratings,`
/// `recommendations,similar`, com parse defensivo ([TmdbJson]).
final class SeriesDetailsModel {
  const SeriesDetailsModel._(this._json, this._id);

  /// Lança [FormatException] sem `id`, porque a resposta não seria de série.
  factory SeriesDetailsModel.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! int) throw const FormatException('detalhes sem id');
    return SeriesDetailsModel._(json, id);
  }

  // Gêneros de TV que o TMDB manda em inglês mesmo com `language=pt-BR`. A
  // chave é o nome, e não o id: se o TMDB traduzir um, vale a tradução dele.
  static const _untranslatedGenres = {
    'Action & Adventure': 'Ação e aventura',
    'Kids': 'Infantil',
    'News': 'Notícias',
    'Reality': 'Reality show',
    'Sci-Fi & Fantasy': 'Ficção e fantasia',
    'Soap': 'Novela',
    'Talk': 'Entrevistas',
    'War & Politics': 'Guerra e política',
  };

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
    nextEpisode: _nextEpisode(),
    status: switch (_json['status']) {
      'Returning Series' => SeriesStatus.returning,
      'Ended' => SeriesStatus.ended,
      'Canceled' => SeriesStatus.canceled,
      _ => null,
    },
    voteAverage: TmdbJson.voteAverage(_json['vote_average']),
    genres: [
      for (final genre in TmdbDetailsJson.genres(_json))
        _untranslatedGenres[genre] ?? genre,
    ],
    cast: TmdbDetailsJson.cast(
      _json['aggregate_credits'],
      characterOf: _mainCharacter,
    ),
    trailers: TmdbDetailsJson.trailers(_json),
    photos: TmdbDetailsJson.photos(_json),
    watchOptions: TmdbDetailsJson.watchOptions(_json),
    seasons: SeasonModel.summaries(_json['seasons']),
    recommendations: _titles('recommendations'),
    similar: _titles('similar'),
    ageRating: TmdbDetailsJson.seriesAgeRating(_json),
  );

  UpcomingEpisode? _nextEpisode() {
    final next = _json['next_episode_to_air'];
    final airDate = TmdbJson.date(TmdbDetailsJson.field(next, 'air_date'));
    final season = TmdbDetailsJson.field(next, 'season_number');
    final number = TmdbDetailsJson.field(next, 'episode_number');
    if (airDate == null || season is! int || number is! int) return null;
    return UpcomingEpisode(season: season, number: number, airDate: airDate);
  }

  List<Series> _titles(String block) => parseTmdbItems(
    TmdbDetailsJson.field(_json[block], 'results'),
    (item) => SeriesModel.fromJson(item).toEntity(),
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
