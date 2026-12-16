import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ja_vi_esse_filme/core/config/app_config.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/network/tmdb_client.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/series/data/datasources/series_remote_data_source.dart';
import 'package:ja_vi_esse_filme/features/series/data/repositories/tmdb_series_repository.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';
import 'package:ja_vi_esse_filme/features/series/domain/repositories/series_repository.dart';

void main() {
  var requests = 0;

  SeriesRepository repositoryWith(String body) => TmdbSeriesRepository(
    remote: SeriesRemoteDataSource(
      client: TmdbClient(
        httpClient: MockClient((request) async {
          requests++;
          return http.Response(body, 200);
        }),
        config: AppConfig(
          tmdbReadToken: 'token-de-teste',
          tmdbBaseUrl: Uri.parse('https://api.themoviedb.org/3'),
        ),
      ),
    ),
  );

  setUp(() => requests = 0);

  test('deve devolver a página pedida da categoria', () async {
    final repository = repositoryWith(
      '{"page":2,"total_pages":5,"results":[{"id":1,"name":"A"}]}',
    );

    final page = await repository.byCategory(SeriesCategory.trending, page: 2);

    expect((page.page, page.hasMore), (2, true));
  });

  test('deve recusar página menor que 1 sem chamar o TMDB', () async {
    final repository = repositoryWith('{}');

    await expectLater(
      () => repository.byCategory(SeriesCategory.trending, page: 0),
      throwsA(isA<RangeError>()),
    );
    expect(requests, 0);
  });

  test('deve devolver a página pedida da busca', () async {
    final repository = repositoryWith(
      '{"page":2,"total_pages":5,"results":[{"id":1,"name":"A"}]}',
    );

    final page = await repository.search(SearchQuery('dark'), page: 2);

    expect((page.page, page.hasMore), (2, true));
  });

  test('deve recusar busca com página menor que 1 sem chamar o TMDB', () async {
    final repository = repositoryWith('{}');

    await expectLater(
      () => repository.search(SearchQuery('dark'), page: 0),
      throwsA(isA<RangeError>()),
    );
    expect(requests, 0);
  });

  test('deve devolver os detalhes da série', () async {
    final repository = repositoryWith('{"id":7,"name":"Dark"}');

    final details = await repository.details(7);

    expect((details.id, details.title), (7, 'Dark'));
  });

  test('deve recusar id menor que 1 sem chamar o TMDB', () async {
    final repository = repositoryWith('{}');

    await expectLater(() => repository.details(0), throwsA(isA<RangeError>()));
    expect(requests, 0);
  });

  for (final (seriesId, number) in [(0, 1), (1, -1)]) {
    test('deve recusar a temporada $number da série $seriesId sem chamar o '
        'TMDB', () async {
      final repository = repositoryWith('{}');

      await expectLater(
        () => repository.season(seriesId, number),
        throwsA(isA<RangeError>()),
      );
      expect(requests, 0);
    });
  }

  test('deve aceitar a temporada 0, dos especiais', () async {
    final season = await repositoryWith('{"name":"Especiais"}').season(1399, 0);

    expect((season.number, season.name, requests), (0, 'Especiais', 1));
  });

  test('deve devolver a página pedida do gênero', () async {
    final repository = repositoryWith(
      '{"page":2,"total_pages":5,"results":[{"id":1,"name":"A"}]}',
    );

    final page = await repository.explore(
      SeriesGenre.comedy,
      const TitleFilter(),
      page: 2,
    );

    expect((page.page, page.hasMore), (2, true));
  });

  test('deve recusar página de gênero menor que 1 sem chamar o TMDB', () async {
    final repository = repositoryWith('{}');

    await expectLater(
      () =>
          repository.explore(SeriesGenre.comedy, const TitleFilter(), page: 0),
      throwsA(isA<RangeError>()),
    );
    expect(requests, 0);
  });
}
