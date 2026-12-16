import '../../../../core/details/title_details.dart';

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
  });

  /// Estreia do primeiro episódio; nula quando o TMDB não informa.
  final DateTime? firstAirDate;

  /// `null` quando o TMDB não informa o número de temporadas.
  final int? seasonCount;
}
