import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/series/data/models/series_model.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  late List<Map<String, Object?>> results;

  setUp(() {
    final json =
        jsonDecode(readFixture('tv_trending_page1.json'))
            as Map<String, Object?>;
    results = (json['results']! as List<Object?>).cast();
  });

  test('deve converter uma série completa na entidade', () {
    final series = SeriesModel.fromJson(results[0]).toEntity();

    expect(
      series,
      Series(
        id: 1399,
        name: 'A Guerra dos Tronos',
        posterPath: '/poster-got.jpg',
        firstAirDate: DateTime(2011, 4, 17),
        voteAverage: 8.4,
      ),
    );
  });

  test('deve aceitar pôster nulo, data vazia e nota inteira', () {
    final series = SeriesModel.fromJson(results[1]).toEntity();

    expect(
      series,
      const Series(id: 202250, name: 'Série Sem Pôster', voteAverage: 5),
    );
  });

  test('deve usar o nome original e ignorar data inválida', () {
    final series = SeriesModel.fromJson(results[2]).toEntity();

    expect(
      series,
      const Series(
        id: 42,
        name: 'Only Original Name',
        posterPath: '/so-original.jpg',
      ),
    );
  });

  test('deve tratar caminho de pôster malformado como sem pôster', () {
    final series = SeriesModel.fromJson(const {
      'id': 1,
      'name': 'X',
      'poster_path': 'https://outro.host/x.jpg',
    }).toEntity();

    expect(series.posterPath, isNull);
  });

  test('deve recusar série sem id', () {
    expect(
      () => SeriesModel.fromJson(const {'name': 'Sem id'}),
      throwsA(isA<FormatException>()),
    );
  });
}
