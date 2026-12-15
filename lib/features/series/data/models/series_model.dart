import '../../../../core/network/tmdb_json.dart';
import '../../domain/entities/series.dart';

/// Item de lista de séries do TMDB (`results[]`), com parse defensivo
/// ([TmdbJson]).
final class SeriesModel {
  const SeriesModel._({
    required this.id,
    required this.name,
    required this.posterPath,
    required this.firstAirDate,
    required this.voteAverage,
  });

  /// Lança [FormatException] sem `id`, porque a série não teria como ser
  /// aberta nem identificada.
  factory SeriesModel.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! int) throw const FormatException('série sem id');
    return SeriesModel._(
      id: id,
      name:
          TmdbJson.nonEmpty(json['name']) ??
          TmdbJson.nonEmpty(json['original_name']) ??
          '',
      posterPath: TmdbJson.imagePath(json['poster_path']),
      firstAirDate: TmdbJson.date(json['first_air_date']),
      voteAverage: TmdbJson.voteAverage(json['vote_average']),
    );
  }

  final int id;
  final String name;
  final String? posterPath;
  final DateTime? firstAirDate;
  final double voteAverage;

  Series toEntity() => Series(
    id: id,
    name: name,
    posterPath: posterPath,
    firstAirDate: firstAirDate,
    voteAverage: voteAverage,
  );
}
