import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/core/widgets/media_kind_selector.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);

  Future<void> pumpSelector(
    WidgetTester tester, {
    MediaKind selected = MediaKind.movies,
    ValueChanged<MediaKind>? onSelected,
  }) => tester.pumpWidget(
    testApp(
      home: Scaffold(
        body: Column(
          children: [
            MediaKindSelector(
              selected: selected,
              onSelected: onSelected ?? (_) {},
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('deve oferecer filmes e séries', (tester) async {
    await pumpSelector(tester);

    expect(find.text(l10n.mediaKindMovies), findsOneWidget);
    expect(find.text(l10n.mediaKindSeries), findsOneWidget);
  });

  testWidgets('deve avisar a opção tocada', (tester) async {
    final chosen = <MediaKind>[];
    await pumpSelector(tester, onSelected: chosen.add);

    await tester.tap(find.text(l10n.mediaKindSeries));

    expect(chosen, [MediaKind.series]);
  });

  testWidgets('deve dizer ao leitor de tela qual está escolhida', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpSelector(tester, selected: MediaKind.series);

    expect(
      tester.getSemantics(find.text(l10n.mediaKindSeries)),
      isSemantics(isSelected: true, isInMutuallyExclusiveGroup: true),
    );
    semantics.dispose();
  });

  testWidgets('deve ocupar a largura da tela, menos a margem', (tester) async {
    useNarrowPhone(tester);
    await pumpSelector(tester);

    final width = tester.getSize(find.byType(SegmentedButton<MediaKind>)).width;
    expect(width, 320 - 2 * 16);
  });

  testWidgets('deve ter pelo menos 56dp de altura', (tester) async {
    await pumpSelector(tester);

    final height = tester
        .getSize(find.byType(SegmentedButton<MediaKind>))
        .height;
    expect(height, greaterThanOrEqualTo(56));
  });

  for (final large in [false, true]) {
    testWidgets('o compacto deve ser mais baixo, com 48dp ou mais, e acessível'
        '${large ? ' com a fonte 2x' : ''}', (tester) async {
      useNarrowPhone(tester);
      if (large) useLargeFont(tester);
      await pumpSelector(tester);
      final regular = tester.getSize(find.byType(SegmentedButton<MediaKind>));
      await tester.pumpWidget(
        testApp(
          home: Scaffold(
            body: Column(
              children: [
                MediaKindSelector.compact(
                  selected: MediaKind.movies,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(SegmentedButton<MediaKind>)).height,
        allOf(greaterThanOrEqualTo(48), regular.height - 8),
      );
      await expectAccessible(tester);
    });

    testWidgets(
      'deve ser acessível num celular estreito${large ? ' com a fonte 2x' : ''}',
      (tester) async {
        useNarrowPhone(tester);
        if (large) useLargeFont(tester);
        await pumpSelector(tester);

        await expectAccessible(tester);
      },
    );
  }
}
