import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ja_vi_esse_filme/core/config/app_config.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/network/tmdb_client.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/series/data/datasources/series_remote_data_source.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';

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

  group('busca', () {
    test('deve pedir search/tv', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('search_tv_page1.json'),
      );

      await dataSource.search(SearchQuery('breaking'), page: 1);

      expect(captured.url.path, '/3/search/tv');
    });

    test('deve mandar o termo e a página só na query', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('search_tv_page1.json'),
      );

      await dataSource.search(SearchQuery('law & order?'), page: 2);

      final query = captured.url.queryParameters;
      expect((query['query'], query['page']), ('law & order?', '2'));
    });

    test('deve pedir sem conteúdo adulto', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('search_tv_page1.json'),
      );

      await dataSource.search(SearchQuery('breaking'), page: 1);

      expect(captured.url.queryParameters['include_adult'], 'false');
    });

    test('deve devolver as séries encontradas e o total', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('search_tv_page1.json'),
      );

      final page = await dataSource.search(SearchQuery('breaking'), page: 1);

      expect(page.totalPages, 4);
      expect(page.items.map((series) => series.id), [1396, 202251]);
    });

    test('deve devolver a página vazia sem resultado', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('search_tv_empty.json'),
      );

      final page = await dataSource.search(SearchQuery('xyzxyz'), page: 1);

      expect(page.items, isEmpty);
    });

    test('deve repassar a falha tipada do cliente', () async {
      final dataSource = dataSourceRespondingWith('{}', 429);

      await expectLater(
        () => dataSource.search(SearchQuery('breaking'), page: 1),
        throwsA(isA<RateLimitFailure>()),
      );
    });
  });

  group('detalhes', () {
    test('deve pedir a série do id', () async {
      final dataSource = dataSourceRespondingWith(
        readFixture('series_details_full.json'),
      );

      await dataSource.details(1399);

      expect(captured.url.path, '/3/tv/1399');
    });

    test(
      'deve pedir elenco, traduções, vídeos, onde assistir, classificação e recomendados no mesmo pedido',
      () async {
        final dataSource = dataSourceRespondingWith(
          readFixture('series_details_full.json'),
        );

        await dataSource.details(1399);

        expect(
          captured.url.queryParameters['append_to_response'],
          'aggregate_credits,translations,videos,watch/providers,content_ratings,'
          'recommendations,similar,images',
        );
      },
    );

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

    test('deve pedir só as imagens sem texto', () async {
      await dataSourceRespondingWith(
        readFixture('series_details_full.json'),
      ).details(1399);

      expect(captured.url.queryParameters['include_image_language'], 'null');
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

  group('temporada', () {
    test('deve pedir a temporada da série', () async {
      await dataSourceRespondingWith(
        readFixture('tv_season.json'),
      ).season(1399, 1);

      expect(captured.url.path, '/3/tv/1399/season/1');
    });

    test('deve ler os episódios, sem os estragados', () async {
      final season = await dataSourceRespondingWith(
        readFixture('tv_season.json'),
      ).season(1399, 1);

      expect(
        [
          for (final episode in season.episodes)
            (
              episode.number,
              episode.name,
              episode.overview,
              episode.airDate,
              episode.runtime,
            ),
        ],
        [
          (
            1,
            'O Inverno Está Chegando',
            'Ned Stark recebe uma visita.',
            DateTime(2011, 4, 17),
            const Duration(minutes: 62),
          ),
          (2, '', '', null, null),
        ],
      );
    });

    test('deve aceitar a temporada sem nome nem episódios', () async {
      final season = await dataSourceRespondingWith('{}').season(1399, 4);

      expect((season.number, season.name), (4, ''));
      expect(season.episodes, isEmpty);
    });
  });

  test('deve pedir o gênero por popularidade, sem conteúdo adulto', () async {
    await dataSourceRespondingWith(
      '{"page":2,"total_pages":3,"results":[]}',
    ).explore(SeriesGenre.comedy, const TitleFilter(), page: 2);

    expect(captured.url.path, '/3/discover/tv');
    expect(
      captured.url.queryParameters,
      allOf(
        containsPair('with_genres', '35'),
        containsPair('include_adult', 'false'),
        containsPair('sort_by', 'popularity.desc'),
        containsPair('page', '2'),
      ),
    );
  });

  test('cada gênero deve pedir o id dele no TMDB', () async {
    final ids = <SeriesGenre, String?>{};

    for (final genre in SeriesGenre.values) {
      await dataSourceRespondingWith(
        '{"page":1,"total_pages":1,"results":[]}',
      ).explore(genre, const TitleFilter(), page: 1);
      ids[genre] = captured.url.queryParameters['with_genres'];
    }

    expect(ids, {
      SeriesGenre.actionAdventure: '10759',
      SeriesGenre.animation: '16',
      SeriesGenre.comedy: '35',
      SeriesGenre.crime: '80',
      SeriesGenre.documentary: '99',
      SeriesGenre.drama: '18',
      SeriesGenre.talk: '10767',
      SeriesGenre.family: '10751',
      SeriesGenre.western: '37',
      SeriesGenre.sciFiFantasy: '10765',
      SeriesGenre.warPolitics: '10768',
      SeriesGenre.kids: '10762',
      SeriesGenre.mystery: '9648',
      SeriesGenre.news: '10763',
      SeriesGenre.soap: '10766',
      SeriesGenre.reality: '10764',
    });
  });

  test('deve pedir todos os gêneros com o filtro escolhido', () async {
    await dataSourceRespondingWith(
      '{"page":1,"total_pages":1,"results":[]}',
    ).explore(
      null,
      const TitleFilter(
        country: OriginCountry.brazil,
        rating: MinimumRating.seven,
        decade: Decade.nineties,
      ),
      page: 1,
    );

    expect(
      (
        captured.url.path,
        captured.url.queryParameters['with_genres'],
        captured.url.queryParameters['with_origin_country'],
        captured.url.queryParameters['vote_average.gte'],
        captured.url.queryParameters['first_air_date.gte'],
      ),
      ('/3/discover/tv', null, 'BR', '7', '1990-01-01'),
    );
  });
}
