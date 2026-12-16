import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/details_state.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/season.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/season_notifier.dart';

import '../../../../helpers/fake_series_repository.dart';

void main() {
  late FakeSeriesRepository repository;

  setUp(() => repository = FakeSeriesRepository());

  SeasonNotifier notifierOf({required int? seriesId, required int? season}) {
    final notifier = SeasonNotifier(
      repository: repository,
      seriesId: seriesId,
      seasonNumber: season,
    );
    addTearDown(notifier.dispose);
    return notifier;
  }

  test('deve carregar os especiais, que são a temporada 0', () async {
    final notifier = notifierOf(seriesId: 7, season: 0);

    final loading = notifier.load();
    repository.completeSeason(Season(number: 0, name: '', episodes: const []));
    await loading;

    expect(
      [notifier.state, repository.requestedSeasons],
      [
        isA<DetailsLoaded<Season>>(),
        [(7, 0)],
      ],
    );
  });

  for (final (seriesId, season) in [(null, 1), (7, null)]) {
    test('não deve gastar pedido com a série $seriesId e a temporada '
        '$season', () async {
      final notifier = notifierOf(seriesId: seriesId, season: season);

      await notifier.load();

      expect(
        [notifier.state, repository.requestedSeasons],
        [isA<DetailsNotFound<Season>>(), isEmpty],
      );
    });
  }
}
