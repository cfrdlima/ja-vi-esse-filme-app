import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/age_rating.dart';
import 'package:ja_vi_esse_filme/features/series/data/models/series_details_model.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  SeriesDetails parseFixture(String name) => SeriesDetailsModel.fromJson(
    jsonDecode(readFixture(name)) as Map<String, Object?>,
  ).toEntity();

  SeriesDetails parse(Map<String, Object?> json) =>
      SeriesDetailsModel.fromJson(json).toEntity();

  String characterWith(Object? roles) => parse({
    'id': 1,
    'aggregate_credits': {
      'cast': [
        {'id': 9, 'name': 'Pessoa', 'roles': roles},
      ],
    },
  }).cast.single.character;

  group('série completa', () {
    late SeriesDetails details;

    setUp(() => details = parseFixture('series_details_full.json'));

    test('deve converter os campos do cabeçalho', () {
      expect(
        (
          details.id,
          details.title,
          details.posterPath,
          details.firstAirDate,
          details.seasonCount,
          details.voteAverage,
        ),
        (
          1399,
          'A Guerra dos Tronos',
          '/poster-got.jpg',
          DateTime(2011, 4, 17),
          8,
          8.46,
        ),
      );
    });

    test('deve converter os gêneros na ordem do TMDB', () {
      expect(details.genres, ['Ficção e fantasia', 'Drama']);
    });

    test('deve usar a sinopse em pt-BR', () {
      expect(
        details.overview,
        'Sete famílias nobres lutam pelo controle da terra de Westeros.',
      );
    });

    test('deve converter o elenco do aggregate_credits pela order', () {
      expect(
        details.cast.map((m) => (m.id, m.name, m.character, m.profilePath)),
        [
          (22970, 'Peter Dinklage', 'Tyrion Lannister', null),
          (239019, 'Kit Harington', 'Jon Snow', '/kit.jpg'),
        ],
      );
    });

    test('deve ficar só com trailer e teaser', () {
      expect(details.trailers.map((trailer) => trailer.key), ['bjqEWgDVPe0']);
    });
  });

  // O TMDB não traduz estes nomes, nem com `language=pt-BR`.
  group('gêneros que chegam em inglês', () {
    const translations = {
      'Action & Adventure': 'Ação e aventura',
      'Kids': 'Infantil',
      'News': 'Notícias',
      'Reality': 'Reality show',
      'Sci-Fi & Fantasy': 'Ficção e fantasia',
      'Soap': 'Novela',
      'Talk': 'Entrevistas',
      'War & Politics': 'Guerra e política',
    };
    for (final MapEntry(key: english, value: portuguese)
        in translations.entries) {
      test('deve traduzir $english', () {
        final details = parse({
          'id': 1,
          'genres': [
            {'id': 1, 'name': english},
          ],
        });

        expect(details.genres, [portuguese]);
      });
    }

    test('deve manter o nome que não conhece', () {
      final details = parse({
        'id': 1,
        'genres': [
          {'id': 1, 'name': 'Mistério'},
        ],
      });

      expect(details.genres, ['Mistério']);
    });
  });

  group('campos nulos ou vazios', () {
    late SeriesDetails details;

    setUp(() => details = parseFixture('series_details_sparse.json'));

    test('deve usar o nome original quando o traduzido vem vazio', () {
      expect(details.title, 'Série Sem Pôster');
    });

    test('deve deixar sem pôster, estreia, temporadas e nota', () {
      expect(
        (
          details.posterPath,
          details.firstAirDate,
          details.seasonCount,
          details.voteAverage,
        ),
        (null, null, null, 0),
      );
    });

    test('deve usar a sinopse do idioma original', () {
      expect(details.overview, 'あらすじ。');
    });

    test('deve manter sem personagem quem vem sem papéis', () {
      expect(details.cast.map((m) => (m.id, m.character)), [(55, '')]);
    });
  });

  group('personagem de quem fez mais de um papel', () {
    test('deve ser o primeiro quando empatam em episódios', () {
      expect(
        characterWith([
          {'character': 'Primeiro', 'episode_count': 3},
          {'character': 'Segundo', 'episode_count': 3},
        ]),
        'Primeiro',
      );
    });

    test('deve ignorar papel sem nome, mesmo com mais episódios', () {
      expect(
        characterWith([
          {'character': '', 'episode_count': 30},
          {'character': 'Com nome', 'episode_count': 1},
        ]),
        'Com nome',
      );
    });

    test('deve tolerar papel quebrado ou sem contagem', () {
      expect(
        characterWith([
          'não é objeto',
          {'character': 'Sem contagem', 'episode_count': null},
        ]),
        'Sem contagem',
      );
    });
  });

  test('deve tratar 0 temporadas como desconhecido', () {
    expect(parse(const {'id': 1, 'number_of_seasons': 0}).seasonCount, isNull);
  });

  test('deve lançar FormatException sem id', () {
    expect(
      () => SeriesDetailsModel.fromJson(const {'name': 'Sem id'}),
      throwsFormatException,
    );
  });

  test('deve converter onde assistir no Brasil', () {
    final details = SeriesDetailsModel.fromJson(
      jsonDecode(readFixture('series_details_full.json'))
          as Map<String, Object?>,
    ).toEntity();

    expect(details.watchOptions.subscription.single.name, 'Max');
  });

  test('deve ler a classificação indicativa da série no Brasil', () {
    final details = SeriesDetailsModel.fromJson(
      jsonDecode(readFixture('series_details_full.json'))
          as Map<String, Object?>,
    ).toEntity();

    expect(details.ageRating, AgeRating.from18);
  });

  group('recomendados', () {
    test(
      'deve converter as recomendadas, sem a adulta e sem o item sem id',
      () {
        expect(parseFixture('series_details_full.json').recommended, [
          Series(
            id: 94997,
            name: 'A Casa do Dragão',
            posterPath: '/dragao.jpg',
            firstAirDate: DateTime(2022, 8, 21),
            voteAverage: 8.4,
          ),
          const Series(id: 44217, name: 'Vikings'),
        ]);
      },
    );

    test('deve usar as semelhantes quando as recomendadas vêm vazias', () {
      final details = parse({
        'id': 7,
        'recommendations': {'page': 1, 'results': <Object?>[]},
        'similar': {
          'page': 1,
          'results': [
            {'id': 1438, 'name': 'The Wire'},
          ],
        },
      });

      expect(details.recommended, [const Series(id: 1438, name: 'The Wire')]);
    });

    test('deve ficar sem recomendadas quando os blocos não vêm', () {
      expect(parse({'id': 7}).recommended, isEmpty);
    });
  });

  test('deve ler as temporadas, sem as estragadas', () {
    final details = parse({
      'id': 1,
      'seasons': [
        {
          'id': 3624,
          'season_number': 1,
          'name': 'Temporada 1',
          'episode_count': 10,
          'poster_path': '/s1.jpg',
        },
        {'season_number': 2, 'name': null, 'episode_count': 8},
        {'name': 'Sem número', 'episode_count': 8},
        {'season_number': 3, 'episode_count': null},
        'lixo',
      ],
    });

    expect(
      [
        for (final season in details.seasons)
          (season.number, season.name, season.episodeCount, season.posterPath),
      ],
      [(1, 'Temporada 1', 10, '/s1.jpg'), (2, '', 8, null)],
    );
  });

  test('deve ficar sem temporadas quando o bloco não vem', () {
    expect(parse({'id': 1}).seasons, isEmpty);
  });

  group('próximo episódio', () {
    test('deve ler a data, a temporada e o episódio', () {
      final next = parse({
        'id': 1,
        'next_episode_to_air': {
          'air_date': '2027-01-10',
          'season_number': 3,
          'episode_number': 4,
        },
      }).nextEpisode!;

      expect(
        (next.airDate, next.season, next.number),
        (DateTime(2027, 1, 10), 3, 4),
      );
    });

    test('sem data ou sem número, deve ficar sem próximo episódio', () {
      expect([
        for (final episode in [
          null,
          'texto',
          {'air_date': null, 'season_number': 3, 'episode_number': 4},
          {'air_date': '2027-01-10', 'season_number': 3},
        ])
          parse({'id': 1, 'next_episode_to_air': episode}).nextEpisode,
      ], everyElement(isNull));
    });

    test('deve ler a situação que a tela mostra', () {
      expect(
        {
          for (final status in [
            'Returning Series',
            'Ended',
            'Canceled',
            'Planned',
            null,
          ])
            status: parse({'id': 1, 'status': status}).status,
        },
        {
          'Returning Series': SeriesStatus.returning,
          'Ended': SeriesStatus.ended,
          'Canceled': SeriesStatus.canceled,
          'Planned': null,
          null: null,
        },
      );
    });
  });
}
