import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/details_state.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/series_details_notifier.dart';

import '../../../../helpers/fake_series_repository.dart';

/// O comportamento comum (repetir, descarte, exceção sem tipo) é do
/// `DetailsNotifier`, coberto pelo teste dos detalhes do filme.
void main() {
  late FakeSeriesRepository repository;

  setUp(() => repository = FakeSeriesRepository());

  SeriesDetailsNotifier notifierFor(int? seriesId) {
    final notifier = SeriesDetailsNotifier(
      repository: repository,
      seriesId: seriesId,
    );
    addTearDown(notifier.dispose);
    return notifier;
  }

  test('deve começar carregando', () {
    expect(notifierFor(7).state, isA<DetailsLoading<SeriesDetails>>());
  });

  test('deve pedir os detalhes do id recebido', () {
    unawaited(notifierFor(7).load());

    expect(repository.requestedDetails, [7]);
  });

  test('deve mostrar os detalhes quando o pedido dá certo', () async {
    final notifier = notifierFor(7);
    final details = SeriesDetails(id: 7, title: 'Dark', overview: '');

    final future = notifier.load();
    repository.completeDetails(details);
    await future;

    expect(
      (notifier.state as DetailsLoaded<SeriesDetails>).details,
      same(details),
    );
  });

  test('deve ir para não encontrada quando o TMDB responde 404', () async {
    final notifier = notifierFor(7);

    final future = notifier.load();
    repository.failDetails(const NotFoundFailure());
    await future;

    expect(notifier.state, isA<DetailsNotFound<SeriesDetails>>());
  });

  test('deve guardar a falha quando o pedido falha', () async {
    final notifier = notifierFor(7);

    final future = notifier.load();
    repository.failDetails(const NetworkFailure());
    await future;

    expect(
      (notifier.state as DetailsError<SeriesDetails>).failure,
      isA<NetworkFailure>(),
    );
  });

  test('deve ir para não encontrada com id inválido', () async {
    final notifier = notifierFor(null);

    await notifier.load();

    expect(notifier.state, isA<DetailsNotFound<SeriesDetails>>());
  });
}
