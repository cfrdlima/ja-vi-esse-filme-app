import 'package:ja_vi_esse_filme/core/details/cast_member.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_category.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_details.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_page.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/repositories/movie_repository.dart';

/// Responde na hora com uma página única de [movies] (vazia por padrão), para os testes do app inteiro
/// (router, `MainApp`) não dependerem de rede nem ficarem com o skeleton
/// animando no `pumpAndSettle`.
class StubMovieRepository implements MovieRepository {
  StubMovieRepository({
    this.movies = const [],
    this.recommended = const [],
    this.cast = const [],
  });

  final List<Movie> movies;

  /// Os recomendados de todo filme.
  final List<Movie> recommended;

  /// O elenco de todo título.
  final List<CastMember> cast;

  @override
  Future<MoviePage> byCategory(
    MovieCategory category, {
    required int page,
  }) async => _page;

  @override
  Future<MoviePage> search(SearchQuery query, {required int page}) async =>
      _page;

  @override
  Future<MovieDetails> details(int id) async => MovieDetails(
    id: id,
    title: 'Filme $id',
    overview: '',
    recommendations: recommended,
    cast: cast,
  );

  MoviePage get _page => MoviePage(items: movies, page: 1, totalPages: 1);
}
