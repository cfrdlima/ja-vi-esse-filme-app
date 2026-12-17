import '../../../../core/details/tmdb_details_json.dart';
import '../../../../core/network/tmdb_json.dart';
import '../../../../core/network/tmdb_page.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import 'movie_model.dart';

/// Resposta de `/movie/{id}` com o `append_to_response`
/// `credits,translations,videos,watch/providers,release_dates,`
/// `recommendations,similar`, com parse defensivo ([TmdbJson]).
final class MovieDetailsModel {
  const MovieDetailsModel._(this._json, this._id);

  /// Lança [FormatException] sem `id`, porque a resposta não seria de filme.
  factory MovieDetailsModel.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! int) throw const FormatException('detalhes sem id');
    return MovieDetailsModel._(json, id);
  }

  final Map<String, Object?> _json;
  final int _id;

  MovieDetails toEntity() => MovieDetails(
    id: _id,
    title:
        TmdbJson.nonEmpty(_json['title']) ??
        TmdbJson.nonEmpty(_json['original_title']) ??
        '',
    overview: TmdbDetailsJson.overview(_json),
    posterPath: TmdbJson.imagePath(_json['poster_path']),
    releaseDate: TmdbJson.date(_json['release_date']),
    runtime: switch (_json['runtime']) {
      final int minutes when minutes > 0 => Duration(minutes: minutes),
      _ => null,
    },
    voteAverage: TmdbJson.voteAverage(_json['vote_average']),
    genres: TmdbDetailsJson.genres(_json),
    cast: TmdbDetailsJson.cast(
      _json['credits'],
      characterOf: (person) => person['character'],
    ),
    trailers: TmdbDetailsJson.trailers(_json),
    photos: TmdbDetailsJson.photos(_json),
    watchOptions: TmdbDetailsJson.watchOptions(_json),
    collectionId: switch (TmdbDetailsJson.field(
      _json['belongs_to_collection'],
      'id',
    )) {
      final int id when id > 0 => id,
      _ => null,
    },
    recommendations: _titles('recommendations'),
    similar: _titles('similar'),
    ageRating: TmdbDetailsJson.movieAgeRating(_json),
  );

  List<Movie> _titles(String block) => parseTmdbItems(
    TmdbDetailsJson.field(_json[block], 'results'),
    (item) => MovieModel.fromJson(item).toEntity(),
  );
}
