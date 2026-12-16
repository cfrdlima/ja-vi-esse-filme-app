import '../../../../core/details/tmdb_details_json.dart';
import '../../../../core/network/tmdb_json.dart';
import '../../../../core/network/tmdb_page.dart';
import '../../domain/entities/season.dart';

/// Temporadas do TMDB, com parse defensivo ([TmdbJson]).
abstract final class SeasonModel {
  /// O bloco `seasons` de `/tv/{id}`.
  static List<SeasonSummary> summaries(Object? seasons) =>
      parseTmdbItems(seasons, (item) {
        final number = item['season_number'];
        if (number is! int) throw const FormatException('temporada sem número');
        return SeasonSummary(
          number: number,
          name: TmdbJson.nonEmpty(item['name']) ?? '',
          episodeCount: switch (item['episode_count']) {
            final int count => count,
            _ => 0,
          },
          posterPath: TmdbJson.imagePath(item['poster_path']),
        );
      });

  /// A resposta de `/tv/{id}/season/{number}`.
  static Season season(Map<String, Object?> json, {required int number}) =>
      Season(
        number: number,
        name: TmdbJson.nonEmpty(json['name']) ?? '',
        episodes: [
          for (final item in TmdbDetailsJson.objects(json['episodes']))
            ?_episode(item),
        ],
      );

  static Episode? _episode(Map<String, Object?> json) {
    final number = json['episode_number'];
    if (number is! int) return null;
    return Episode(
      number: number,
      name: TmdbJson.nonEmpty(json['name']) ?? '',
      overview: TmdbJson.nonEmpty(json['overview']) ?? '',
      airDate: TmdbJson.date(json['air_date']),
      runtime: switch (json['runtime']) {
        final int minutes when minutes > 0 => Duration(minutes: minutes),
        _ => null,
      },
    );
  }
}
