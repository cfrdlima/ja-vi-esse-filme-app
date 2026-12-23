import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/widgets/poster_grid.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/screens/explore_series_screen.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/explore_series_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/my_streamings_notifier.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_my_streamings_repository.dart';
import '../../../../helpers/fake_series_repository.dart';
import '../../../../helpers/test_app.dart';

MyStreamingsNotifier _myStreamings() {
  final notifier = MyStreamingsNotifier(
    repository: FakeMyStreamingsRepository({8}),
  );
  unawaited(notifier.load());
  return notifier;
}

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late FakeSeriesRepository repository;
  late List<Series> tapped;

  setUp(() {
    repository = FakeSeriesRepository();
    tapped = [];
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    SeriesGenre? genre = SeriesGenre.comedy,
  }) => tester.pumpWidget(
    testApp(
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _myStreamings()),
          ChangeNotifierProvider(
            create: (_) {
              final notifier = ExploreSeriesNotifier(
                repository: repository,
                genre: genre,
              );
              unawaited(notifier.load());
              return notifier;
            },
          ),
        ],
        child: ExploreSeriesScreen(
          onSeriesTap: tapped.add,
          onChooseStreamings: () async {},
        ),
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

  Future<void> choose(WidgetTester tester, String filter, String option) async {
    await tester.tap(find.widgetWithText(FilterChip, filter));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(option));
    await tester.tap(find.text(option));
    // O skeleton anima sem parar: só espera a folha fechar.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('sem gênero, deve mostrar "Todos os gêneros" na barra', (
    tester,
  ) async {
    await pumpScreen(tester, genre: null);

    expect(find.widgetWithText(AppBar, l10n.genresAll), findsOneWidget);
  });

  testWidgets('escolher o país e a nota deve pedir a lista com os dois', (
    tester,
  ) async {
    await pumpScreen(tester);
    repository.complete(seriesPage(page: 1, totalPages: 1));
    await tester.pump();

    await choose(tester, l10n.filterCountry, l10n.countryBrazil);
    repository.complete(seriesPage(page: 1, totalPages: 1));
    await tester.pump();
    await choose(tester, l10n.filterRating, l10n.filterRatingAtLeast(7));

    expect(repository.requestedFilters, const [
      TitleFilter(),
      TitleFilter(country: OriginCountry.brazil),
      TitleFilter(country: OriginCountry.brazil, rating: MinimumRating.seven),
    ]);
  });

  testWidgets('o foco deve continuar no filtro quando a lista muda de estado', (
    tester,
  ) async {
    await pumpScreen(tester);
    final chip = find.widgetWithText(FilterChip, l10n.filterCountry);
    Focus.of(
      tester.element(
        find.descendant(of: chip, matching: find.byType(Row)).first,
      ),
    ).requestFocus();
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus;

    repository.complete(seriesPage(page: 1, totalPages: 1));
    await tester.pump();
    await tester.pump();

    expect(
      (
        FocusManager.instance.primaryFocus == focused,
        find
            .descendant(
              of: chip,
              matching: find.byWidget(focused!.context!.widget),
            )
            .evaluate()
            .length,
      ),
      (true, 1),
    );
  });

  testWidgets('o vazio de um filtro deve oferecer limpar os filtros', (
    tester,
  ) async {
    await pumpScreen(tester);
    repository.complete(seriesPage(page: 1, totalPages: 1));
    await tester.pump();
    await choose(tester, l10n.filterCountry, l10n.countryBrazil);
    repository.complete(seriesPage(page: 1, count: 0));
    await tester.pump();

    final message = find.text(l10n.exploreSeriesEmpty).evaluate().length;
    await tester.ensureVisible(find.text(l10n.filterClear));
    await tester.tap(find.text(l10n.filterClear));
    await tester.pump();

    expect(
      (message, repository.requestedFilters.last),
      (1, const TitleFilter()),
    );
  });

  testWidgets('o chip dos streamings deve pedir a lista com eles', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pump();

    await tester.tap(find.widgetWithText(FilterChip, l10n.streamingsTitle));

    expect(
      repository.requestedFilters.last,
      const TitleFilter(streamings: {8}),
    );
  });

  testWidgets('deve oferecer os filtros do tipo dela', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text(l10n.filterMore));
    await tester.pump();

    expect(
      [find.text(l10n.filterNetwork), find.text(l10n.filterStudio)],
      [findsOneWidget, findsNothing],
    );
  });

  testWidgets('na Animação, não deve oferecer o sem desenhos', (tester) async {
    await pumpScreen(tester, genre: SeriesGenre.animation);

    expect(find.text(l10n.filterNoAnimation), findsNothing);
  });

  testWidgets('nos outros gêneros, deve oferecer o sem desenhos', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text(l10n.filterNoAnimation), findsOneWidget);
  });
}
