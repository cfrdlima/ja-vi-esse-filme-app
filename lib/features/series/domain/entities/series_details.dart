import '../../../../core/details/recommended_titles.dart';
import '../../../../core/details/title_details.dart';
import 'season.dart';
import 'series.dart';

/// Detalhes de uma série, como a tela de detalhes os mostra.
final class SeriesDetails extends TitleDetails {
  SeriesDetails({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    this.firstAirDate,
    this.seasonCount,
    super.voteAverage,
    super.ageRating,
    super.genres,
    super.cast,
    super.trailers,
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
}
