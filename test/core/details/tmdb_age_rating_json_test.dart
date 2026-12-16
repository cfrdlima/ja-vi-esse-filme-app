import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/age_rating.dart';
import 'package:ja_vi_esse_filme/core/details/tmdb_details_json.dart';

void main() {
  group('série', () {
    AgeRating? parse(Object? results) => TmdbDetailsJson.seriesAgeRating({
      'content_ratings': {'results': results},
    });

    AgeRating? parseBrazil(Object? rating) => parse([
      {'iso_3166_1': 'US', 'rating': 'TV-MA'},
      {'descriptors': <Object?>[], 'iso_3166_1': 'BR', 'rating': rating},
    ]);

    for (final (text, rating) in [
      ('L', AgeRating.everyone),
      ('6', AgeRating.from6),
      ('10', AgeRating.from10),
      ('12', AgeRating.from12),
      ('14', AgeRating.from14),
      ('16', AgeRating.from16),
      ('18', AgeRating.from18),
    ]) {
      test('deve converter a classificação "$text" do Brasil', () {
        expect(parseBrazil(text), rating);
      });
    }

    for (final (text, rating) in [
      ('AL', AgeRating.everyone),
      ('A6', AgeRating.from6),
      ('A10', AgeRating.from10),
      ('A12', AgeRating.from12),
      ('A14', AgeRating.from14),
      ('A16', AgeRating.from16),
      ('A18', AgeRating.from18),
      (' 16 ', AgeRating.from16),
    ]) {
      test('deve tratar "$text" como a classificação oficial', () {
        expect(parseBrazil(text), rating);
      });
    }

    for (final value in ['', 'A', '13', 'TV-14', '120', 12, null]) {
      test('não deve ter classificação com o valor ${value ?? 'nulo'}', () {
        expect(parseBrazil(value), isNull);
      });
    }

    test('não deve usar a classificação de outro país', () {
      expect(
        parse([
          {'iso_3166_1': 'DE', 'rating': '16'},
        ]),
        isNull,
      );
    });

    test('deve tolerar uma resposta fora do formato', () {
      expect([
        TmdbDetailsJson.seriesAgeRating(const {}),
        TmdbDetailsJson.seriesAgeRating(const {'content_ratings': 'x'}),
        parse(null),
        parse(['não é objeto']),
      ], everyElement(isNull));
    });
  });

  group('filme', () {
    AgeRating? parse(Object? results) => TmdbDetailsJson.movieAgeRating({
      'release_dates': {'results': results},
    });

    Map<String, Object?> release(int type, Object? certification) => {
      'certification': certification,
      'type': type,
    };

    AgeRating? parseBrazil(Object? releases) => parse([
      {
        'iso_3166_1': 'US',
        'release_dates': [release(3, 'R')],
      },
      {'iso_3166_1': 'BR', 'release_dates': releases},
    ]);

    test('deve usar a classificação do cinema, e não a do digital', () {
      expect(
        parseBrazil([release(4, '16'), release(3, '14')]),
        AgeRating.from14,
      );
    });

    test('deve usar a mais restritiva entre os lançamentos no cinema', () {
      expect(
        parseBrazil([release(3, '12'), release(3, '14'), release(3, 'L')]),
        AgeRating.from14,
      );
    });

    test('deve usar a mais restritiva quando a do cinema vem vazia', () {
      expect(
        parseBrazil([release(3, ''), release(4, '10'), release(6, '12')]),
        AgeRating.from12,
      );
    });

    test('não deve usar a classificação de outro país', () {
      expect(
        parse([
          {
            'iso_3166_1': 'DE',
            'release_dates': [release(3, '16')],
          },
        ]),
        isNull,
      );
    });

    test('deve tolerar uma resposta fora do formato', () {
      expect([
        TmdbDetailsJson.movieAgeRating(const {}),
        parse('x'),
        parseBrazil(null),
        parseBrazil(['não é objeto']),
        parseBrazil([release(3, null)]),
      ], everyElement(isNull));
    });
  });
}
