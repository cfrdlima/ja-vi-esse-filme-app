import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/network/tmdb_page.dart';

void main() {
  int idOf(Map<String, Object?> item) => switch (item['id']) {
    final int id => id,
    _ => throw const FormatException('sem id'),
  };

  Map<String, Object?> pageWith(List<Object?> results) => {
    'page': 1,
    'total_pages': 4,
    'results': results,
  };

  test('deve ler a página e o total', () {
    final page = parseTmdbPage(pageWith(const []), idOf);

    expect((page.page, page.totalPages), (1, 4));
  });

  test('deve descartar o item quebrado e manter os outros', () {
    final page = parseTmdbPage(
      pageWith([
        {'title': 'sem id'},
        'texto solto',
        {'id': 7},
      ]),
      idOf,
    );

    expect(page.items, [7]);
  });

  test('deve descartar o item adulto', () {
    final page = parseTmdbPage(
      pageWith([
        {'id': 1, 'adult': true},
        {'id': 2, 'adult': false},
      ]),
      idOf,
    );

    expect(page.items, [2]);
  });

  test('deve manter o item sem o campo adult', () {
    final page = parseTmdbPage(
      pageWith([
        {'id': 1},
        {'id': 2, 'adult': null},
      ]),
      idOf,
    );

    expect(page.items, [1, 2]);
  });

  test('deve lançar UnexpectedFailure sem page ou total_pages', () {
    expect(
      () => parseTmdbPage(const {'results': <Object?>[]}, idOf),
      throwsA(isA<UnexpectedFailure>()),
    );
  });
}
