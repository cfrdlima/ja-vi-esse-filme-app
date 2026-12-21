import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';
import 'package:ja_vi_esse_filme/features/tonight/domain/entities/suggestion.dart';
import 'package:ja_vi_esse_filme/features/tonight/domain/usecases/title_draw.dart';

void main() {
  /// Páginas de 2 títulos: a página 1 tem 10 e 11; a 2, 20 e 21…
  PagedResult<Suggestion> pageOf(int page, {required int totalPages}) =>
      PagedResult(
        items: [
          if (page <= totalPages)
            for (var i = 0; i < 2; i++)
              Suggestion(
                id: page * 10 + i,
                title: 'T$page$i',
                date: DateTime(2000),
              ),
        ],
        page: page,
        totalPages: totalPages,
      );

  TitleDraw draw({
    int totalPages = 2,
    Set<int> seen = const {},
    Set<int> unfit = const {},
    List<int>? requested,
    int seed = 1,
  }) => TitleDraw(
    fetchPage: (page) async {
      requested?.add(page);
      return pageOf(page, totalPages: totalPages);
    },
    wasSeen: (id) async => seen.contains(id),
    fits: (id) async => !unfit.contains(id),
    random: Random(seed),
    now: () => DateTime(2026, 12, 21),
  );

  Future<List<int?>> take(TitleDraw draw, int count) async => [
    for (var i = 0; i < count; i++) (await draw.next())?.id,
  ];

  test('não deve repetir até mostrar todos', () async {
    expect((await take(draw(), 4)).toSet(), {10, 11, 20, 21});
  });

  test('depois de mostrar todos, deve começar de novo', () async {
    expect((await take(draw(), 5)).last, isNotNull);
  });

  test('deve pular o que a pessoa já viu', () async {
    expect((await take(draw(seen: {10, 20, 21}), 2)).toSet(), {11});
  });

  test('deve pular o que não serve para as escolhas', () async {
    expect((await take(draw(unfit: {10, 20, 21}), 2)).toSet(), {11});
  });

  test('tudo visto ou nada encontrado não deve dar título', () async {
    expect(
      [
        await draw(seen: {10, 11, 20, 21}).next(),
        await draw(totalPages: 0).next(),
      ],
      [null, null],
    );
  });

  test(
    'deve ficar entre as primeiras páginas, as dos mais conhecidos',
    () async {
      final requested = <int>[];
      final many = draw(totalPages: 500, requested: requested);

      await take(many, TitleDraw.maxPages * 2);

      expect(
        [
          requested.toSet().length,
          requested.every((p) => p <= TitleDraw.maxPages),
        ],
        [TitleDraw.maxPages, true],
      );
    },
  );

  test('quem já viu quase tudo não deve esperar sem fim', () async {
    final checks = <int>[];
    final endless = TitleDraw(
      fetchPage: (page) async => pageOf(page, totalPages: 500),
      wasSeen: (id) async {
        checks.add(id);
        return true;
      },
      fits: (_) async => true,
      random: Random(1),
      now: () => DateTime(2026, 12, 21),
      maxSkips: 3,
    );

    final drawn = await endless.next();

    expect((drawn != null, checks.length), (true, 3));
  });

  test('com dois títulos, não deve dar o mesmo duas vezes seguidas', () async {
    final repeated = <int>[];
    for (var seed = 0; seed < 30; seed++) {
      final ids = await take(draw(totalPages: 1, seed: seed), 6);
      for (var i = 1; i < ids.length; i++) {
        if (ids[i] == ids[i - 1]) repeated.add(seed);
      }
    }

    expect(repeated, isEmpty);
  });

  test('se a lista esvaziar no meio, não deve dar título', () async {
    var totalPages = 1;
    final shrinking = TitleDraw(
      fetchPage: (page) async => pageOf(page, totalPages: totalPages),
      wasSeen: (_) async => false,
      fits: (_) async => true,
      random: Random(1),
      now: () => DateTime(2026, 12, 21),
    );
    await take(shrinking, 2);
    totalPages = 0;

    expect(await take(shrinking, 2), [null, null]);
  });

  test('cancelado, deve parar de consultar a Estante', () async {
    final checks = <int>[];
    late final TitleDraw cancelled;
    cancelled = TitleDraw(
      fetchPage: (page) async => pageOf(page, totalPages: 500),
      wasSeen: (id) async {
        checks.add(id);
        cancelled.cancel();
        return true;
      },
      fits: (_) async => true,
      random: Random(1),
      now: () => DateTime(2026, 12, 21),
    );

    expect([await cancelled.next(), checks.length], [null, 1]);
  });

  test('quem já viu quase tudo não deve receber o que não serve', () async {
    final checks = <int>[];
    final strict = TitleDraw(
      fetchPage: (page) async => pageOf(page, totalPages: 500),
      wasSeen: (_) async => true,
      fits: (id) async {
        checks.add(id);
        return false;
      },
      random: Random(1),
      now: () => DateTime(2026, 12, 21),
      maxSkips: 3,
    );

    expect((await strict.next(), checks.length), (null, 3));
  });

  test('não deve sortear o que ainda não estreou ou não tem data', () async {
    final upcoming = TitleDraw(
      fetchPage: (page) async => PagedResult(
        items: [
          Suggestion(id: 1, title: 'Futuro', date: DateTime(2026, 12, 22)),
          const Suggestion(id: 2, title: 'Sem data'),
          Suggestion(id: 3, title: 'De hoje', date: DateTime(2026, 12, 21)),
        ],
        page: page,
        totalPages: 1,
      ),
      wasSeen: (_) async => false,
      fits: (_) async => true,
      random: Random(1),
      now: () => DateTime(2026, 12, 21, 10),
    );

    expect((await take(upcoming, 3)).toSet(), {3});
  });
}
