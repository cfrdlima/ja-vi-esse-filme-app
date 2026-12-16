import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/recommended_titles.dart';

void main() {
  // O próprio número faz as vezes do título e do id dele.
  List<int> recommended({
    List<int> recommendations = const [],
    List<int> similar = const [],
  }) => recommendedTitles<int>(
    ownId: 7,
    recommendations: recommendations,
    similar: similar,
    idOf: (title) => title,
  );

  test('deve usar os recomendados na ordem do TMDB', () {
    expect(recommended(recommendations: [3, 1, 2], similar: [9]), [3, 1, 2]);
  });

  test('deve usar os semelhantes quando não há recomendados', () {
    expect(recommended(similar: [9, 8]), [9, 8]);
  });

  test('não deve recomendar o próprio título', () {
    expect(recommended(recommendations: [1, 7, 2]), [1, 2]);
  });

  test('deve usar os semelhantes quando só o próprio título é recomendado', () {
    expect(recommended(recommendations: [7], similar: [9]), [9]);
  });

  test('deve mostrar uma vez só o título repetido', () {
    expect(recommended(recommendations: [1, 2, 1]), [1, 2]);
  });

  test('deve cortar em 15', () {
    expect(
      recommended(recommendations: [for (var i = 100; i < 120; i++) i]),
      [for (var i = 100; i < 115; i++) i],
    );
  });

  test('deve ficar vazio sem recomendados nem semelhantes', () {
    expect(recommended(), isEmpty);
  });
}
