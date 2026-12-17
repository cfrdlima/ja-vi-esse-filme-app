import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/error/retry_wait.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person_summary.dart';
import 'package:ja_vi_esse_filme/features/people/presentation/state/trending_people_notifier.dart';

import '../../../../helpers/fake_person_repository.dart';

void main() {
  const person = PersonSummary(id: 1, name: 'Fernanda Torres');
  late FakePersonRepository repository;
  late TrendingPeopleNotifier notifier;

  setUp(() {
    repository = FakePersonRepository()..trendingAnswer = const [person];
    notifier = TrendingPeopleNotifier(repository: repository);
  });

  test('deve trazer os atores em alta', () async {
    await notifier.loadIfNeeded();

    expect(notifier.people, [person]);
  });

  test('com a lista em mãos, não deve pedir de novo', () async {
    await notifier.loadIfNeeded();
    await notifier.loadIfNeeded();

    expect(repository.trendingCalls, 1);
  });

  test('durante o pedido, não deve pedir outra vez', () async {
    await Future.wait([notifier.loadIfNeeded(), notifier.loadIfNeeded()]);

    expect(repository.trendingCalls, 1);
  });

  test(
    'a falha deve ficar calada, e a próxima visita tentar de novo',
    () async {
      repository.trendingAnswer = const NetworkFailure();
      await notifier.loadIfNeeded();
      final afterFailure = notifier.people;
      repository.trendingAnswer = const [person];
      await notifier.loadIfNeeded();

      expect(
        [afterFailure, notifier.people],
        [
          isEmpty,
          [person],
        ],
      );
    },
  );

  test('a resposta depois do dispose deve ser descartada', () async {
    final loading = notifier.loadIfNeeded();
    notifier.dispose();

    await expectLater(loading, completes);
  });

  for (final (name, failure, wait) in const [
    (
      'com o prazo do TMDB',
      RateLimitFailure(retryAfter: Duration(seconds: 20)),
      Duration(seconds: 20),
    ),
    ('sem prazo', RateLimitFailure(), maxRetryWait),
  ]) {
    test('depois de um 429 $name, só deve pedir no fim da espera', () {
      fakeAsync((async) {
        repository.trendingAnswer = failure;
        unawaited(notifier.loadIfNeeded());
        async.elapse(wait - const Duration(seconds: 1));
        unawaited(notifier.loadIfNeeded());
        async.flushMicrotasks();
        final during = repository.trendingCalls;

        async.elapse(const Duration(seconds: 1));
        unawaited(notifier.loadIfNeeded());
        async.flushMicrotasks();

        expect((during, repository.trendingCalls), (1, 2));
        notifier.dispose();
      });
    });
  }

  test('uma lista vazia também é resposta: não deve pedir de novo', () async {
    repository.trendingAnswer = const <PersonSummary>[];
    await notifier.loadIfNeeded();
    await notifier.loadIfNeeded();

    expect(repository.trendingCalls, 1);
  });
}
