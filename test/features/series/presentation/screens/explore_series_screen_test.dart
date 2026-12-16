import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/widgets/poster_grid.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/screens/explore_series_screen.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/explore_series_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_series_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late FakeSeriesRepository repository;
  late List<Series> tapped;

  setUp(() {
    repository = FakeSeriesRepository();
    tapped = [];
  });

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpWidget(
    testApp(
      home: ChangeNotifierProvider(
        create: (_) {
          final notifier = ExploreSeriesNotifier(
            repository: repository,
            genre: SeriesGenre.comedy,
          );
          unawaited(notifier.load());
          return notifier;
        },
        child: ExploreSeriesScreen(onSeriesTap: tapped.add),
      ),
    ),
  );

  testWidgets('deve mostrar o gênero na barra e o skeleton', (tester) async {
    await pumpScreen(tester);

    expect(
      [
        find.widgetWithText(AppBar, l10n.genreComedy),
        find.byType(PosterGridSkeleton),
        repository.requestedGenres,
      ],
      [
        findsOneWidget,
        findsOneWidget,
        [SeriesGenre.comedy],
      ],
    );
  });

  testWidgets('deve avisar do vazio', (tester) async {
    await pumpScreen(tester);
    repository.complete(seriesPage(page: 1, count: 0));
    await tester.pump();

    expect(find.text(l10n.discoverSeriesEmpty), findsOneWidget);
  });

  testWidgets('deve pedir de novo depois do erro', (tester) async {
    await pumpScreen(tester);
    repository.fail(const NetworkFailure());
    await tester.pump();

    await tester.tap(find.byType(RetryButton));
    await tester.pump();

    expect(repository.requestedPages, [1, 1]);
  });

  testWidgets('deve avisar o título tocado', (tester) async {
    await pumpScreen(tester);
    repository.complete(seriesPage(page: 1, totalPages: 1));
    await tester.pump();

    await tester.tap(find.byType(SeriesPoster).first);

    expect(tapped.single.id, 100);
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpScreen(tester);
    repository.complete(seriesPage(page: 1, totalPages: 1));
    await tester.pump();

    await expectAccessible(tester);
  });
}
