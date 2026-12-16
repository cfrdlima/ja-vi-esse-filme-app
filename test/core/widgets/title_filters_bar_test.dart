import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/core/widgets/title_filters_bar.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  // Com a fonte de verdade: a dos testes é bem mais larga.
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await inter.load();
  });

  Future<void> pumpBar(
    WidgetTester tester,
    TitleFilter filter, {
    MediaKind kind = MediaKind.movies,
  }) => tester.pumpWidget(
    testApp(
      home: Scaffold(
        body: TitleFiltersBar(kind: kind, filter: filter, onChanged: (_) {}),
      ),
    ),
  );

  testWidgets('cada país deve ter o nome dele, o Brasil primeiro e o resto em '
      'ordem alfabética', (tester) async {
    final labels = <OriginCountry, String>{};

    for (final country in OriginCountry.values) {
      await pumpBar(tester, TitleFilter(country: country));
      labels[country] = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(FilterChip).first,
              matching: find.byType(Text),
            ),
          )
          .first
          .data!;
    }

    expect(labels, {
      OriginCountry.brazil: 'Brasil',
      OriginCountry.germany: 'Alemanha',
      OriginCountry.argentina: 'Argentina',
      OriginCountry.southKorea: 'Coreia do Sul',
      OriginCountry.spain: 'Espanha',
      OriginCountry.unitedStates: 'Estados Unidos',
      OriginCountry.france: 'França',
      OriginCountry.india: 'Índia',
      OriginCountry.italy: 'Itália',
      OriginCountry.japan: 'Japão',
      OriginCountry.mexico: 'México',
      OriginCountry.portugal: 'Portugal',
      OriginCountry.unitedKingdom: 'Reino Unido',
      OriginCountry.turkey: 'Turquia',
    });
  });

  testWidgets('nenhum valor escolhido deve ser cortado em 320dp com a fonte '
      '2x', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    final cut = <String>[];

    for (final country in OriginCountry.values) {
      await pumpBar(
        tester,
        TitleFilter(country: country, rating: MinimumRating.eight),
      );
      for (final label in tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(FilterChip),
          matching: find.byType(RichText),
        ),
      )) {
        if (label.getMaxIntrinsicWidth(double.infinity) >
            label.size.width + 1) {
          cut.add(label.text.toPlainText());
        }
      }
    }

    expect(cut, isEmpty);
  });

  testWidgets('deve ser acessível com os filtros escolhidos', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpBar(
      tester,
      const TitleFilter(
        country: OriginCountry.unitedStates,
        rating: MinimumRating.eight,
      ),
    );

    await expectAccessible(tester);
  });

  group('mais filtros', () {
    final l10n = lookupAppLocalizations(AppLocale.locale);

    testWidgets('os outros filtros só devem aparecer no toque', (tester) async {
      await pumpBar(tester, const TitleFilter());
      final before = find.text(l10n.filterDecade).evaluate().length;

      await tester.tap(find.text(l10n.filterMore));
      await tester.pump();

      expect(
        [
          before,
          for (final text in [
            l10n.filterDecade,
            l10n.filterRuntime,
            l10n.filterAge,
            l10n.filterMore,
          ])
            find.text(text).evaluate().length,
        ],
        [0, 1, 1, 1, 0],
      );
    });

    testWidgets('com um deles escolhido, já deve abrir à vista', (
      tester,
    ) async {
      await pumpBar(tester, const TitleFilter(decade: Decade.nineties));

      expect(find.text(l10n.filterDecadeOf(1990)), findsOneWidget);
    });

    testWidgets('nas séries, deve oferecer só a década', (tester) async {
      await pumpBar(tester, const TitleFilter(), kind: MediaKind.series);

      expect(
        [
          find.text(l10n.filterMore).evaluate().length,
          find.text(l10n.filterDecade).evaluate().length,
          find.text(l10n.filterRuntime).evaluate().length,
        ],
        [0, 1, 0],
      );
    });

    testWidgets('com tudo à vista, deve caber na fonte 2x em 320dp', (
      tester,
    ) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await pumpBar(tester, const TitleFilter(maximumAge: MaximumAge.twelve));

      await expectAccessible(tester);
    });
  });
}
