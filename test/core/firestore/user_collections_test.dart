import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/firestore/user_collections.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';

void main() {
  group('UserCollections.titles', () {
    test('deve guardar os filmes na coleção movies', () {
      expect(UserCollections.titles(MediaKind.movies), 'movies');
    });

    // O mesmo id do TMDB pode ser um filme e uma série (decisão 026).
    test('deve guardar as séries na coleção series', () {
      expect(UserCollections.titles(MediaKind.series), 'series');
    });

    test('deve apagar na exclusão da conta a coleção de cada tipo', () {
      expect(
        UserCollections.all,
        containsAll(MediaKind.values.map(UserCollections.titles)),
      );
    });
  });
}
