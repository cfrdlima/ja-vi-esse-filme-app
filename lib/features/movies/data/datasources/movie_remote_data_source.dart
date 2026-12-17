import '../../../../core/error/failures.dart';
import '../../../../core/explore/discover_query.dart';
import '../../../../core/explore/title_filter.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/network/tmdb_client.dart';
import '../../../../core/network/tmdb_json.dart';
import '../../../../core/network/tmdb_page.dart';
import '../../../../core/search/search_query.dart';
import '../../domain/entities/movie_category.dart';
import '../../domain/entities/movie_details.dart';
import '../../domain/entities/movie_genre.dart';
import '../../domain/entities/movie_page.dart';
import '../../domain/entities/movie_saga.dart';
import '../models/movie_details_model.dart';
import '../models/movie_model.dart';

/// Filmes do TMDB: listas e detalhes. O [TmdbClient] já converte status e
/// erros de rede em falhas tipadas; aqui só o JSON vira entidade.
class MovieRemoteDataSource {
  MovieRemoteDataSource({required this._client});

  final TmdbClient _client;

  // "Em cartaz" e "Em breve" dependem do país: sem a região, o TMDB devolve
  // os lançamentos de outros mercados.
  static const _region = 'BR';

  Future<MoviePage> byCategory(
    MovieCategory category, {
    required int page,
  }) async {
    final json = await _client.get(
      _pathOf(category),
      query: {
        'page': '$page',
        if (_dependsOnRegion(category)) 'region': _region,
      },
    );
    return _parsePage(json);
  }

  Future<MoviePage> search(SearchQuery query, {required int page}) async {
    final json = await _client.get(
      'search/movie',
      query: {
        'query': query.text,
        'page': '$page',
        // O app é para 13+ (política de privacidade, seção 11). O padrão do
        // TMDB já é false, mas fica explícito para não depender dele.
        'include_adult': 'false',
      },
    );
    return _parsePage(json);
  }

  /// Detalhes com tudo o que a tela mostra no mesmo pedido: elenco, traduções
  /// (decisão 008), vídeos, onde assistir, classificação e recomendados. Os
  /// semelhantes vêm sempre, para a reserva não custar um segundo pedido.
  Future<MovieDetails> details(int id) async {
    final json = await _client.get(
      'movie/$id',
      query: {
        'append_to_response':
            'credits,translations,videos,watch/providers,release_dates,'
            'recommendations,similar,images',
        // Sem este filtro, o `language=pt-BR` deixa só os vídeos em
        // português, e a maioria dos filmes ficaria sem trailer. O `pt`
        // sozinho só traz os de Portugal: os do Brasil pedem o `pt-BR`
        // (conferido no emulador, sessão 013).
        'include_video_language': 'pt-BR,pt,en',
        // `null` aqui é o das imagens sem idioma, as que não têm texto.
        'include_image_language': 'null',
      },
    );
    try {
      return MovieDetailsModel.fromJson(json).toEntity();
    } on FormatException {
      throw const UnexpectedFailure('detalhes do filme sem id');
    }
  }

  Future<MovieSaga> saga(int collectionId) async {
    final json = await _client.get('collection/$collectionId');
    return MovieSaga(
      movies: parseTmdbItems(
        json['parts'],
        // A documentação mostra `name` nos filmes da coleção, e a API já
        // respondeu com `title`: vale o que vier.
        (item) => MovieModel.fromJson({
          ...item,
          'title': TmdbJson.nonEmpty(item['title']) ?? item['name'],
        }).toEntity(),
      ),
    );
  }

  /// Os mais populares primeiro. Sem [genre], todos os gêneros.
  Future<MoviePage> explore(
    MovieGenre? genre,
    TitleFilter filter, {
    required int page,
  }) async {
    final genreId = genre == null ? null : _idOf(genre);
    final json = await _client.get(
      'discover/movie',
      query: discoverQuery(
        filter,
        kind: MediaKind.movies,
        genreId: genreId,
        page: page,
      ),
    );
    return _parsePage(json);
  }

  static int _idOf(MovieGenre genre) => switch (genre) {
    MovieGenre.action => 28,
    MovieGenre.animation => 16,
    MovieGenre.adventure => 12,
    MovieGenre.comedy => 35,
    MovieGenre.crime => 80,
    MovieGenre.documentary => 99,
    MovieGenre.drama => 18,
    MovieGenre.family => 10751,
    MovieGenre.fantasy => 14,
    MovieGenre.western => 37,
    MovieGenre.scienceFiction => 878,
    MovieGenre.war => 10752,
    MovieGenre.history => 36,
    MovieGenre.mystery => 9648,
    MovieGenre.music => 10402,
    MovieGenre.romance => 10749,
    MovieGenre.thriller => 53,
    MovieGenre.horror => 27,
  };

  bool _dependsOnRegion(MovieCategory category) => switch (category) {
    MovieCategory.nowPlaying || MovieCategory.upcoming => true,
    MovieCategory.trending || MovieCategory.topRated => false,
  };

  String _pathOf(MovieCategory category) => switch (category) {
    MovieCategory.trending => 'trending/movie/week',
    MovieCategory.nowPlaying => 'movie/now_playing',
    MovieCategory.upcoming => 'movie/upcoming',
    MovieCategory.topRated => 'movie/top_rated',
  };

  MoviePage _parsePage(Map<String, Object?> json) =>
      parseTmdbPage(json, (item) => MovieModel.fromJson(item).toEntity());
}
