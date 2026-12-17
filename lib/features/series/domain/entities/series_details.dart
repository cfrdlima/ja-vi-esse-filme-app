import '../../../../core/details/recommended_titles.dart';
import '../../../../core/details/title_details.dart';
import 'season.dart';
import 'series.dart';

/// O episódio que ainda vai ao ar.
final class UpcomingEpisode {
  const UpcomingEpisode({
    required this.season,
    required this.number,
    required this.airDate,
  });

  final int season;
  final int number;
  final DateTime airDate;
}

/// A situação da série, só as que respondem "ainda vai ter mais?".
enum SeriesStatus { returning, ended, canceled }

/// Detalhes de uma série, como a tela de detalhes os mostra.
final class SeriesDetails extends TitleDetails {
  SeriesDetails({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    this.firstAirDate,
    this.seasonCount,
    this.nextEpisode,
    this.status,
    super.voteAverage,
    super.ageRating,
    super.genres,
    super.cast,
    super.trailers,
    super.photos,
    super.watchOptions,
    List<SeasonSummary> seasons = const [],
    List<Series> recommendations = const [],
    List<Series> similar = const [],
  }) : seasons = SeasonSummary.inViewingOrder(seasons),
       recommended = recommendedTitles(
         ownId: id,
         recommendations: recommendations,
         similar: similar,
         idOf: (title) => title.id,
       );

  /// As séries de "Recomendados"; vazio quando o TMDB não tem nem semelhantes.
  final List<Series> recommended;

  /// Na ordem em que se assiste, só as que já têm episódios.
  final List<SeasonSummary> seasons;

  /// Estreia do primeiro episódio; nula quando o TMDB não informa.
  final DateTime? firstAirDate;

  /// `null` quando o TMDB não informa o número de temporadas.
  final int? seasonCount;

  /// `null` sem episódio marcado.
  final UpcomingEpisode? nextEpisode;

  /// `null` quando o TMDB não informa, ou informa uma que a tela não mostra.
  final SeriesStatus? status;
}
