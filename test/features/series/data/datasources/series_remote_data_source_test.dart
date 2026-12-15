import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ja_vi_esse_filme/core/config/app_config.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/network/tmdb_client.dart';
import 'package:ja_vi_esse_filme/features/series/data/datasources/series_remote_data_source.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  late http.Request captured;

  SeriesRemoteDataSource dataSourceRespondingWith(
    String body, [
    int status = 200,
  ]) => SeriesRemoteDataSource(
    client: TmdbClient(
      httpClient: MockClient((request) async {
        captured = request;
        return http.Response(
          body,
          status,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
      config: AppConfig(
        tmdbReadToken: 'token-de-teste',
        tmdbBaseUrl: Uri.parse('https://api.themoviedb.org/3'),
      ),
    ),
  );

  for (final (category, path) in [
    (SeriesCategory.trending, '/3/trending/tv/week'),
    (SeriesCategory.onTheAir, '/3/tv/on_the_air'),
    (SeriesCategory.topRated, '/3/tv/top_rated'),
  ]) {
    test('deve pedir $path em ${category.name}', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('tv_trending_page1.json'),
      );

      await dataSource.byCategory(category, page: 1);

      expect(captured.url.path, path);
    });
  }

  test('deve pedir a página na query', () async {
    final dataSource = dataSourceRespondingWith(
      readFixture('tv_trending_page1.json'),
    );

    await dataSource.byCategory(SeriesCategory.trending, page: 3);

    expect(captured.url.queryParameters['page'], '3');
  });

  test('deve devolver a página com as séries e o total', () async {
    final dataSource = dataSourceRespondingWith(
      readFixture('tv_trending_page1.json'),
    );

    final page = await dataSource.byCategory(SeriesCategory.trending, page: 1);

    expect((page.page, page.totalPages, page.items.length), (1, 1000, 3));
  });

  test('deve descartar o item sem id e manter os outros', () async {
    final dataSource = dataSourceRespondingWith(
      '{"page":1,"total_pages":1,"results":[{"name":"Sem id"},{"id":7,"name":"Com id"}]}',
    );

    final page = await dataSource.byCategory(SeriesCategory.trending, page: 1);

    expect(page.items.map((series) => series.id), [7]);
  });

  test('deve lançar UnexpectedFailure sem page ou total_pages', () async {
    final dataSource = dataSourceRespondingWith('{"results":[]}');

    await expectLater(
      () => dataSource.byCategory(SeriesCategory.trending, page: 1),
      throwsA(isA<UnexpectedFailure>()),
    );
  });

  test('deve repassar a falha tipada do cliente', () async {
    final dataSource = dataSourceRespondingWith('{}', 429);

    await expectLater(
      () => dataSource.byCategory(SeriesCategory.trending, page: 1),
      throwsA(isA<RateLimitFailure>()),
    );
  });

  group('detalhes', () {
    test('deve pedir a série do id', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('series_details_full.json'),
      );

      await dataSource.details(1399);

      expect(captured.url.path, '/3/tv/1399');
    });

    test('deve pedir elenco, traduções e vídeos no mesmo pedido', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('series_details_full.json'),
      );

      await dataSource.details(1399);

      expect(
        captured.url.queryParameters['append_to_response'],
        'aggregate_credits,translations,videos',
      );
    });

    test('deve pedir vídeos em português e em inglês', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('series_details_full.json'),
      );

      await dataSource.details(1399);

      expect(
        captured.url.queryParameters['include_video_language'],
        'pt-BR,pt,en',
      );
    });

    test('deve devolver os detalhes da série', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('series_details_full.json'),
      );

      final details = await dataSource.details(1399);

      expect((details.id, details.title), (1399, 'A Guerra dos Tronos'));
    });

    test(
      'deve lançar UnexpectedFailure quando a resposta vem sem id',
      () async {
        final dataSource = dataSourceRespondingWith('{"name":"Sem id"}');

        await expectLater(
          () => dataSource.details(1),
          throwsA(isA<UnexpectedFailure>()),
        );
      },
    );

    test('deve repassar o não encontrado do cliente', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('tmdb_error_404.json'),
        404,
      );

      await expectLater(
        () => dataSource.details(1),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
