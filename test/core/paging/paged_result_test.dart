import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';

void main() {
  const item = 'Filme';

  test('deve ter mais páginas quando a página atual é menor que o total', () {
    const page = PagedResult(items: [item], page: 1, totalPages: 3);

    expect(page.hasMore, isTrue);
  });

  test('não deve ter mais páginas na última página', () {
    const page = PagedResult(items: [item], page: 3, totalPages: 3);

    expect(page.hasMore, isFalse);
  });

  test('não deve ter mais páginas quando o total vem zerado', () {
    const page = PagedResult<String>(items: [], page: 1, totalPages: 0);

    expect(page.hasMore, isFalse);
  });
}
