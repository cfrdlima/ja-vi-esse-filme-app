import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/people/data/models/person_model.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  Person parse(Map<String, Object?> json) =>
      PersonModel.fromJson(json).toEntity();

  Person full() => parse(
    jsonDecode(readFixture('person_full.json')) as Map<String, Object?>,
  );

  Map<String, Object?> translation(String language, String biography) => {
    'iso_639_1': language,
    'data': {'biography': biography},
  };

  Person withCast(List<Object?> cast) => parse({
    'id': 1,
    'combined_credits': {'cast': cast},
  });

  test('deve ler o nome, a biografia e a foto', () {
    final person = full();

    expect(
      (person.id, person.name, person.biography, person.photoPath),
      (
        12930,
        'Sônia Braga',
        'Atriz brasileira, conhecida por Aquarius e Bacurau.',
        '/sonia.jpg',
      ),
    );
  });

  test('deve trazer só os filmes em que atuou, do mais votado', () {
    expect([for (final m in full().movies) m.title], ['Bacurau', 'Aquarius']);
  });

  test('deve trazer as séries à parte, sem as entrevistas', () {
    expect([for (final s in full().series) s.name], ['Gabriela']);
  });

  test('deve recusar a resposta sem id', () {
    expect(() => parse({'name': 'Alguém'}), throwsFormatException);
  });

  test('deve aceitar a pessoa só com id', () {
    final person = parse({'id': 1, 'biography': null, 'profile_path': null});

    expect(
      [
        person.name,
        person.biography,
        person.photoPath,
        person.movies,
        person.series,
      ],
      ['', '', null, isEmpty, isEmpty],
    );
  });

  test('deve preferir outra tradução em português à inglesa', () {
    final person = parse({
      'id': 1,
      'biography': '',
      'translations': {
        'translations': [
          translation('en', 'Actress.'),
          translation('pt', 'Actriz.'),
        ],
      },
    });

    expect(person.biography, 'Actriz.');
  });

  test('deve usar a biografia em inglês sem nenhuma em português', () {
    final person = parse({
      'id': 1,
      'biography': ' ',
      'translations': {
        'translations': [
          translation('fr', 'Actrice.'),
          translation('pt', ''),
          translation('en', 'Actress.'),
        ],
      },
    });

    expect(person.biography, 'Actress.');
  });

  test('deve descartar título sem id, adulto ou de tipo desconhecido', () {
    final person = withCast([
      {'title': 'Sem id', 'media_type': 'movie'},
      {'id': 2, 'title': 'Adulto', 'adult': true, 'media_type': 'movie'},
      {'id': 3, 'title': 'Outro'},
      'lixo',
      {'id': 4, 'title': 'Bom', 'media_type': 'movie'},
    ]);

    expect([for (final m in person.movies) m.id], [4]);
  });

  for (final character in [
    'Self',
    'self - Host',
    'Himself',
    'Herself (voice)',
    'Themselves',
    'Ele mesmo',
    'Ela Mesma',
    'Allen Bauer (archive footage)',
  ]) {
    test('deve tratar "$character" como participação, e não papel', () {
      final person = withCast([
        {'id': 1, 'media_type': 'movie', 'character': character},
        {'id': 2, 'media_type': 'movie', 'character': 'Clara'},
      ]);

      expect([for (final m in person.movies) m.id], [2]);
    });
  }

  test('um personagem que só começa com "Self" deve contar como papel', () {
    final person = withCast([
      {'id': 1, 'media_type': 'movie', 'character': 'Selfridge'},
      {'id': 2, 'media_type': 'movie', 'character': 'Clara'},
    ]);

    expect([for (final m in person.movies) m.id], [1, 2]);
  });

  test('deve trazer também o que a pessoa dirigiu ou criou, sem repetir', () {
    final person = parse({
      'id': 1,
      'combined_credits': {
        'cast': [
          {
            'id': 10,
            'title': 'Atuou e dirigiu',
            'vote_count': 50,
            'character': 'Ele',
            'media_type': 'movie',
          },
        ],
        'crew': [
          {
            'id': 10,
            'title': 'Atuou e dirigiu',
            'vote_count': 50,
            'job': 'Director',
            'media_type': 'movie',
          },
          {
            'id': 11,
            'title': 'Só dirigiu',
            'vote_count': 90,
            'job': 'Director',
            'media_type': 'movie',
          },
          {
            'id': 12,
            'title': 'Só produziu',
            'vote_count': 99,
            'job': 'Producer',
            'media_type': 'movie',
          },
          {
            'id': 13,
            'name': 'Criou',
            'vote_count': 5,
            'job': 'Creator',
            'media_type': 'tv',
          },
        ],
      },
    });

    expect(
      [
        [for (final movie in person.movies) movie.title],
        [for (final series in person.series) series.name],
      ],
      [
        ['Só dirigiu', 'Atuou e dirigiu'],
        ['Criou'],
      ],
    );
  });

  test('apresentador que dirigiu um título deve manter os programas dele', () {
    final person = parse({
      'id': 1,
      'combined_credits': {
        'cast': [
          {
            'id': 20,
            'name': 'Programa',
            'character': 'Self - Host',
            'media_type': 'tv',
          },
        ],
        'crew': [
          {
            'id': 21,
            'title': 'Documentário',
            'job': 'Director',
            'media_type': 'movie',
          },
        ],
      },
    });

    expect((person.movies.length, person.series.length), (1, 1));
  });

  test('dirigir um episódio não deve trazer a série', () {
    final person = parse({
      'id': 1,
      'combined_credits': {
        'crew': [
          {'id': 13, 'name': 'Série', 'job': 'Director', 'media_type': 'tv'},
        ],
      },
    });

    expect(person.series, isEmpty);
  });
}
