import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/season.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/seasons_section.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  const seasons = [
    SeasonSummary(number: 1, name: 'Temporada 1', episodeCount: 10),
    SeasonSummary(number: 2, name: '', episodeCount: 1),
    SeasonSummary(number: 0, name: '', episodeCount: 3),
  ];
  late List<SeasonSummary> tapped;

  setUp(() => tapped = []);

  Future<void> pumpSection(WidgetTester tester) => tester.pumpWidget(
    testApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SeasonsSection(seasons: seasons, onSeasonTap: tapped.add),
        ),
      ),
    ),
  );

  testWidgets('deve dar nome à temporada sem nome e aos especiais', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(
      [
        find.text(l10n.seasonName(1)),
        find.text(l10n.seasonName(2)),
        find.text(l10n.seasonSpecials),
      ],
      [findsOneWidget, findsOneWidget, findsOneWidget],
    );
  });

  testWidgets('deve ler o nome e os episódios num botão só', (tester) async {
    await pumpSection(tester);

    expect(find.bySemanticsLabel('Temporada 1, 10 episódios'), findsOneWidget);
    expect(find.bySemanticsLabel('Temporada 2, 1 episódio'), findsOneWidget);
  });

  testWidgets('deve avisar a temporada tocada', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.text('Temporada 1'));

    expect(tapped, [seasons.first]);
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpSection(tester);

    await expectAccessible(tester);
  });
}
