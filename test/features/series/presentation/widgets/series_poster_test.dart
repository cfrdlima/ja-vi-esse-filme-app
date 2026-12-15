import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);

  Future<void> pumpPoster(WidgetTester tester, String name) =>
      tester.pumpWidget(
        testApp(
          home: SeriesPoster(series: Series(id: 1, name: name)),
        ),
      );

  testWidgets('deve ler o nome da série', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPoster(tester, 'Dark');

    expect(find.bySemanticsLabel('Dark'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('deve avisar quando a série não tem nome', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPoster(tester, '');

    expect(find.bySemanticsLabel(l10n.seriesUntitled), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('deve desenhar a TV no lugar do pôster ausente', (tester) async {
    await pumpPoster(tester, 'Dark');

    expect(find.byIcon(Icons.tv_outlined), findsOneWidget);
  });

  testWidgets('deve avisar o toque no pôster', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      testApp(
        home: SeriesPoster(
          series: const Series(id: 1, name: 'Dark'),
          onTap: () => taps++,
        ),
      ),
    );

    await tester.tap(find.byType(SeriesPoster));

    expect(taps, 1);
  });
}
