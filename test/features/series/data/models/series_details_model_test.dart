import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/series/data/models/series_details_model.dart';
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
      expect(details.genres, ['Sci-Fi & Fantasy', 'Drama']);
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
}
