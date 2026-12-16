import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ja_vi_esse_filme/core/config/app_config.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/network/tmdb_client.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/movies/data/datasources/movie_remote_data_source.dart';
import 'package:ja_vi_esse_filme/features/movies/data/repositories/tmdb_movie_repository.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_category.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_genre.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/repositories/movie_repository.dart';

void main() {
  var requests = 0;

  MovieRepository repositoryWith(String body) {
    final client = TmdbClient(
      httpClient: MockClient((request) async {
        requests++;
        return http.Response(body, 200);
      }),
      config: AppConfig(
        tmdbReadToken: 'token-de-teste',
        tmdbBaseUrl: Uri.parse('https://api.themoviedb.org/3'),
      ),
    );
    return TmdbMovieRepository(remote: MovieRemoteDataSource(client: client));
  }

  setUp(() => requests = 0);

  test('deve devolver a página pedida da categoria', () async {
    final repository = repositoryWith(
      '{"page":2,"total_pages":5,"results":[{"id":1,"title":"A"}]}',
    );

    final page = await repository.byCategory(MovieCategory.trending, page: 2);

    expect((page.page, page.hasMore), (2, true));
  });

  test('deve recusar página menor que 1 sem chamar o TMDB', () async {
    final repository = repositoryWith('{}');

    await expectLater(
      () => repository.byCategory(MovieCategory.topRated, page: 0),
      throwsA(isA<RangeError>()),
    );
    expect(requests, 0);
  });

  group('busca', () {
    test('deve devolver a página pedida da busca', () async {
      final repository = repositoryWith(
        '{"page":2,"total_pages":2,"results":[{"id":1,"title":"A"}]}',
      );

      final page = await repository.search(SearchQuery('matrix'), page: 2);

      expect((page.page, page.hasMore), (2, false));
    });

    test('deve recusar página menor que 1 sem chamar o TMDB', () async {
      final repository = repositoryWith('{}');

      await expectLater(
        () => repository.search(SearchQuery('matrix'), page: 0),
        throwsA(isA<RangeError>()),
      );
      expect(requests, 0);
    });
  });

  group('saga', () {
    test('deve devolver os filmes da coleção em ordem de lançamento', () async {
      final repository = repositoryWith(
        '{"id":10,"parts":['
        '{"id":2,"title":"O segundo","release_date":"1980-05-20"},'
        '{"id":3,"title":"","name":"Com name","release_date":""},'
        '{"id":1,"title":"O primeiro","release_date":"1977-05-25"},'
        '{"title":"Sem id"},'
        '{"id":4,"title":"Adulto","adult":true}]}',
      );

      final saga = await repository.saga(10);

      expect(
        [for (final movie in saga.movies) movie.title],
        ['O primeiro', 'O segundo', 'Com name'],
      );
    });

    test('deve aceitar a coleção sem filmes', () async {
      final saga = await repositoryWith('{"id":10}').saga(10);

      expect(saga.movies, isEmpty);
    });

    test('deve recusar id menor que 1 sem chamar o TMDB', () async {
      final repository = repositoryWith('{}');

      await expectLater(() => repository.saga(0), throwsA(isA<RangeError>()));
      expect(requests, 0);
    });
  });

  group('detalhes', () {
    test('deve devolver os detalhes do filme pedido', () async {
      final repository = repositoryWith('{"id":7,"title":"Filme"}');

      final details = await repository.details(7);

      expect((details.id, details.title), (7, 'Filme'));
    });

    test('deve recusar id menor que 1 sem chamar o TMDB', () async {
      final repository = repositoryWith('{}');

      await expectLater(
        () => repository.details(0),
        throwsA(isA<RangeError>()),
      );
      expect(requests, 0);
    });
  });

  test('deve devolver a página pedida do gênero', () async {
    final repository = repositoryWith(
      '{"page":2,"total_pages":5,"results":[{"id":1,"title":"A"}]}',
    );

    final page = await repository.explore(
      MovieGenre.comedy,
      const TitleFilter(),
      page: 2,
    );

    expect((page.page, page.hasMore), (2, true));
  });

  test('deve recusar página de gênero menor que 1 sem chamar o TMDB', () async {
    final repository = repositoryWith('{}');

    await expectLater(
      () => repository.explore(MovieGenre.comedy, const TitleFilter(), page: 0),
      throwsA(isA<RangeError>()),
    );
    expect(requests, 0);
  });
}
