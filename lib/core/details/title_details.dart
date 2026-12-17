import 'age_rating.dart';
import 'cast_member.dart';
import 'trailer.dart';
import 'watch_options.dart';

/// O que os detalhes de um filme e os de uma série têm em comum. Cada um
/// acrescenta o que é só dele.
abstract base class TitleDetails {
  TitleDetails({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.voteAverage = 0,
    this.ageRating,
    List<String> genres = const [],
    List<CastMember> cast = const [],
    List<Trailer> trailers = const [],
    List<String> photos = const [],
    WatchOptions? watchOptions,
  }) : genres = List.unmodifiable(genres),
       cast = List.unmodifiable(cast.take(maxCast)),
       trailers = List.unmodifiable(
         _distinctKeys(_byRelevance(trailers)).take(maxTrailers),
       ),
       photos = List.unmodifiable(photos.take(maxPhotos)),
       watchOptions = watchOptions ?? WatchOptions();

  /// Teto do elenco mostrado, na ordem de crédito.
  static const maxCast = 15;

  /// Teto dos trailers mostrados, já na ordem de relevância.
  static const maxTrailers = 3;

  /// Teto das fotos: os filmes famosos têm centenas.
  static const maxPhotos = 10;

  static const _preferredLanguage = 'pt';
  static const _preferredCountry = 'BR';

  final int id;
  final String title;

  /// Vazio quando não há sinopse em nenhum idioma que o app mostra.
  final String overview;
  final String? posterPath;
  final double voteAverage;

  /// `null` quando o TMDB não tem a classificação do Brasil.
  final AgeRating? ageRating;
  final List<String> genres;
  final List<CastMember> cast;

  /// Oficiais primeiro, depois os em português, depois os do Brasil, depois
  /// trailer antes de teaser.
  final List<Trailer> trailers;

  /// Os caminhos das fotos no TMDB.
  final List<String> photos;

  /// Vazio quando o título não está em nenhum serviço no Brasil.
  final WatchOptions watchOptions;

  // O TMDB pode cadastrar o mesmo vídeo em dois idiomas. Depois da ordem,
  // fica o primeiro, que é o mais relevante.
  static Iterable<Trailer> _distinctKeys(Iterable<Trailer> trailers) {
    final seen = <String>{};
    return trailers.where((trailer) => seen.add(trailer.key));
  }

  // O `sort` do Dart não é estável, por isso o índice original desempata.
  static Iterable<Trailer> _byRelevance(List<Trailer> trailers) {
    // Pesos em potência de 2: cada critério vale mais que os seguintes juntos.
    int rank(Trailer trailer) =>
        (trailer.official ? 0 : 8) +
        (trailer.language == _preferredLanguage ? 0 : 4) +
        (trailer.country == _preferredCountry ? 0 : 2) +
        (trailer.kind == TrailerKind.trailer ? 0 : 1);
    final entries = [...trailers.indexed]
      ..sort(
        (a, b) => switch (rank(a.$2).compareTo(rank(b.$2))) {
          0 => a.$1.compareTo(b.$1),
          final order => order,
        },
      );
    return entries.map((entry) => entry.$2);
  }
}
