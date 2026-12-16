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
              Suggestion(id: page * 10 + i, title: 'T$page$i'),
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
    );

    expect([await cancelled.next(), checks.length], [null, 1]);
  });
}
