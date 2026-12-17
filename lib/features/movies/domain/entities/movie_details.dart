import '../../../../core/details/recommended_titles.dart';
import '../../../../core/details/title_details.dart';
import 'movie.dart';

/// Detalhes de um filme, como a tela de detalhes os mostra.
final class MovieDetails extends TitleDetails {
  MovieDetails({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    this.releaseDate,
    this.runtime,
    this.collectionId,
    super.voteAverage,
    super.ageRating,
    super.genres,
    super.cast,
    super.trailers,
    super.photos,
    super.watchOptions,
    List<Movie> recommendations = const [],
    List<Movie> similar = const [],
  }) : recommended = recommendedTitles(
         ownId: id,
         recommendations: recommendations,
         similar: similar,
         idOf: (title) => title.id,
       );

  /// Os filmes de "Recomendados"; vazio quando o TMDB não tem nem semelhantes.
  final List<Movie> recommended;

  /// A coleção de que o filme faz parte; `null` quando ele não é de nenhuma.
  final int? collectionId;

  final DateTime? releaseDate;

  /// `null` quando o TMDB não informa a duração.
  final Duration? runtime;
}
