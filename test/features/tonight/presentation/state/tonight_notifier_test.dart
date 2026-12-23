import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_genre.dart';
import 'package:ja_vi_esse_filme/features/tonight/domain/entities/suggestion.dart';
import 'package:ja_vi_esse_filme/features/tonight/presentation/state/tonight_notifier.dart';
import 'package:ja_vi_esse_filme/features/tonight/presentation/state/tonight_state.dart';

void main() {
  late List<(MovieGenre?, TitleFilter)> requests;
  late List<Completer<PagedResult<Suggestion>>> pending;
  late TonightNotifier<MovieGenre> notifier;

  setUp(() {
    requests = [];
    pending = [];
    notifier = TonightNotifier<MovieGenre>(
      explore: (genre, filter, {required page}) {
        requests.add((genre, filter));
        final completer = Completer<PagedResult<Suggestion>>();
        pending.add(completer);
        return completer.future;
      },
      wasSeen: (_) async => false,
      fits: (_, _) async => true,
      random: Random(1),
      now: () => DateTime(2026, 12, 21),
    );
  });

  tearDown(() => notifier.dispose());

  Future<void> answer(String title) async {
    pending
        .removeAt(0)
        .complete(
          PagedResult(
            items: [Suggestion(id: 1, title: title, date: DateTime(2000))],
            page: 1,
            totalPages: 1,
          ),
        );
    await pumpEventQueue();
  }

  String? drawnTitle() => switch (notifier.state) {
    TonightDrawn(:final suggestion) => suggestion.title,
    _ => null,
  };

  test('com streamings iniciais, deve sortear neles e poder limpar', () async {
    final started = TonightNotifier<MovieGenre>(
      shared: const TitleFilter(streamings: {8}),
      explore: (genre, filter, {required page}) {
        requests.add((genre, filter));
        return Completer<PagedResult<Suggestion>>().future;
      },
      wasSeen: (_) async => false,
      fits: (_, _) async => true,
      random: Random(1),
      now: () => DateTime(2026, 12, 21),
    );
    addTearDown(started.dispose);

    unawaited(started.draw());

    expect(
      [requests.single.$2.streamings, started.hasChoices],
      [
        {8},
        true,
      ],
    );
  });

  test('vindo da outra aba sem desenhos, deve sortear sem desenhos', () async {
    final started = TonightNotifier<MovieGenre>(
      shared: const TitleFilter(noAnimation: true),
      explore: (genre, filter, {required page}) {
        requests.add((genre, filter));
        return Completer<PagedResult<Suggestion>>().future;
      },
      wasSeen: (_) async => false,
      fits: (_, _) async => true,
      random: Random(1),
      now: () => DateTime(2026, 12, 21),
    );
    addTearDown(started.dispose);

    unawaited(started.draw());

    expect(requests.single.$2.noAnimation, isTrue);
  });

  test('deve sortear entre os bem avaliados', () async {
    unawaited(notifier.draw());
    await answer('Filme');

    expect(
      [requests, drawnTitle()],
      [
        [
          (
            null,
            const TitleFilter(rating: MinimumRating.seven, knownOnly: true),
          ),
        ],
        'Filme',
      ],
    );
  });

  test(
    'trocar o gênero deve sortear de novo e descartar o pedido antigo',
    () async {
      unawaited(notifier.draw());
      notifier.selectGenre(MovieGenre.comedy);
      await answer('Antigo');
      final before = drawnTitle();
      await answer('Comédia');

      expect(
        [requests.last.$1, before, drawnTitle()],
        [MovieGenre.comedy, null, 'Comédia'],
      );
    },
  );

  test('trocar o filtro deve sortear com ele', () {
    notifier.applyFilter(notifier.filter.withRuntime(MovieRuntime.upTo90));

    expect(
      requests.single.$2,
      const TitleFilter(
        rating: MinimumRating.seven,
        runtime: MovieRuntime.upTo90,
        knownOnly: true,
      ),
    );
  });

  test('o toque repetido não deve sortear duas vezes', () {
    unawaited(notifier.draw());
    unawaited(notifier.draw());

    expect(requests.length, 1);
  });

  test(
    'a falha deve virar erro, e sortear de novo deve tentar outra vez',
    () async {
      unawaited(notifier.draw());
      pending.removeAt(0).completeError(const NetworkFailure());
      await pumpEventQueue();
      final failed = notifier.state;

      unawaited(notifier.draw());
      await answer('Filme');

      expect([failed, drawnTitle()], [isA<TonightError>(), 'Filme']);
    },
  );

  test('sem título, deve ficar vazio, e limpar deve tirar o gênero e os '
      'filtros', () async {
    notifier.selectGenre(MovieGenre.western);
    pending
        .removeAt(0)
        .complete(const PagedResult(items: [], page: 1, totalPages: 0));
    await pumpEventQueue();
    final empty = notifier.state;

    notifier.clearFilters();

    expect(
      [empty, requests.last],
      [
        isA<TonightEmpty>(),
        (null, const TitleFilter(rating: MinimumRating.seven, knownOnly: true)),
      ],
    );
  });

  test('limpar deve voltar para a nota 7 e tirar as outras escolhas', () {
    notifier.applyFilter(
      notifier.filter
          .withRating(MinimumRating.eight)
          .withCountry(OriginCountry.brazil),
    );
    final before = notifier.hasChoices;

    notifier.clearFilters();

    expect(
      [before, notifier.hasChoices, requests.last.$2],
      [
        true,
        false,
        const TitleFilter(rating: MinimumRating.seven, knownOnly: true),
      ],
    );
  });
}
