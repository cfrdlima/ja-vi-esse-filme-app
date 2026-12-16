import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/media/by_media_kind.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';

void main() {
  const values = ByMediaKind(movies: 'filmes', series: 'séries');

  test('deve dar o valor dos filmes', () {
    expect(values.of(MediaKind.movies), 'filmes');
  });

  test('deve dar o valor das séries', () {
    expect(values.of(MediaKind.series), 'séries');
  });
}
