import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/shelf/data/repositories/unavailable_shelf_repository.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_entry.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_mark.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_title.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/title_copy.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/usecases/was_watched.dart';

import '../../../../helpers/fake_shelf_repository.dart';

void main() {
  late FakeShelfRepository shelf;

  setUp(() => shelf = FakeShelfRepository());

  OnShelf marked(ShelfMark mark) => OnShelf(
    ShelfTitle(
      copy: TitleCopy(titleId: 7, title: 'Filme', posterPath: null),
      cachedAt: DateTime(2026),
      marks: {mark: DateTime(2026)},
    ),
  );

  test('o que tem a marca Já vi foi visto', () async {
    final seen = WasWatched(shelf)(7);
    shelf.emit(marked(ShelfMark.watched));

    expect(await seen, isTrue);
  });

  test('outra marca não conta como visto', () async {
    final seen = WasWatched(shelf)(7);
    shelf.emit(marked(ShelfMark.watchlist));

    expect(await seen, isFalse);
  });

  test('sem conta, nada foi visto', () async {
    expect(await const WasWatched(UnavailableShelfRepository())(7), isFalse);
  });

  test('a falha não deve impedir a resposta', () async {
    final seen = WasWatched(shelf)(7);
    shelf.emitError(const NetworkFailure());

    expect(await seen, isFalse);
  });

  test('a espera deve ter um teto', () async {
    final seen = WasWatched(shelf, maxWait: Duration.zero)(7);

    expect(await seen, isFalse);
  });

  test('depois da resposta, não deve continuar ouvindo o título', () async {
    final seen = WasWatched(shelf)(7);
    shelf.emit(marked(ShelfMark.watched));
    await seen;

    expect(shelf.activeWatches, 0);
  });

  test('o logout no meio deve responder que não', () async {
    final seen = WasWatched(shelf, maxWait: const Duration(minutes: 5))(7);
    shelf.endWatch();

    expect(await seen, isFalse);
  });
}
