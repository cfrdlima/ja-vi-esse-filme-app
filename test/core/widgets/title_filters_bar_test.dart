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
    ValueChanged<TitleFilter>? onChanged,
    bool offersNoAnimation = true,
  }) => tester.pumpWidget(
    testApp(
      home: Scaffold(
        body: TitleFiltersBar(
          kind: kind,
          filter: filter,
          onChanged: onChanged ?? (_) {},
          offersNoAnimation: offersNoAnimation,
        ),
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

    for (final (kind, filter) in [
      for (final country in OriginCountry.values)
        (
          MediaKind.movies,
          TitleFilter(country: country, rating: MinimumRating.eight),
        ),
      for (final theme in TitleTheme.values)
        (MediaKind.movies, TitleFilter(theme: theme)),
      for (final studio in Studio.values)
        (MediaKind.movies, TitleFilter(studio: studio)),
      for (final network in Network.values)
        (MediaKind.series, TitleFilter(network: network)),
    ]) {
      await pumpBar(tester, filter, kind: kind);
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

    testWidgets('com qualquer um deles escolhido, já deve abrir à vista', (
      tester,
    ) async {
      final hidden = <TitleFilter>[];
      for (final filter in const [
        TitleFilter(decade: Decade.nineties),
        TitleFilter(runtime: MovieRuntime.upTo90),
        TitleFilter(maximumAge: MaximumAge.ten),
        TitleFilter(theme: TitleTheme.christmas),
        TitleFilter(studio: Studio.pixar),
        TitleFilter(network: Network.hbo),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await pumpBar(tester, filter);
        if (find.text(l10n.filterMore).evaluate().isNotEmpty) {
          hidden.add(filter);
        }
      }

      expect(hidden, isEmpty);
    });

    testWidgets('cada tipo deve ter só os filtros que valem para ele', (
      tester,
    ) async {
      final shown = <List<String>>[];
      for (final kind in MediaKind.values) {
        await tester.pumpWidget(const SizedBox());
        await pumpBar(tester, const TitleFilter(), kind: kind);
        await tester.tap(find.text(l10n.filterMore));
        await tester.pump();
        shown.add([
          for (final text in [
            l10n.filterDecade,
            l10n.filterRuntime,
            l10n.filterAge,
            l10n.filterTheme,
            l10n.filterStudio,
            l10n.filterNetwork,
          ])
            if (find.text(text).evaluate().isNotEmpty) text,
        ]);
      }

      expect(shown, [
        [
          l10n.filterDecade,
          l10n.filterRuntime,
          l10n.filterAge,
          l10n.filterTheme,
          l10n.filterStudio,
        ],
        [l10n.filterDecade, l10n.filterTheme, l10n.filterNetwork],
      ]);
    });

    testWidgets('nas séries, cada escolha deve ir para o filtro dela', (
      tester,
    ) async {
      final chosen = <TitleFilter>[];
      await pumpBar(
        tester,
        const TitleFilter(),
        kind: MediaKind.series,
        onChanged: chosen.add,
      );
      await tester.tap(find.text(l10n.filterMore));
      await tester.pump();

      for (final (chip, option) in [
        (l10n.filterTheme, l10n.themeChristmas),
        (l10n.filterNetwork, 'HBO'),
      ]) {
        await tester.tap(find.text(chip));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(option));
        await tester.tap(find.text(option));
        await tester.pumpAndSettle();
      }

      expect(chosen, const [
        TitleFilter(theme: TitleTheme.christmas),
        TitleFilter(network: Network.hbo),
      ]);
    });

    testWidgets('com tudo à vista, deve caber na fonte 2x em 320dp', (
      tester,
    ) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await pumpBar(tester, const TitleFilter(maximumAge: MaximumAge.twelve));

      await expectAccessible(tester);
    });

    testWidgets('cada escolha deve ir para o filtro dela', (tester) async {
      final chosen = <TitleFilter>[];
      await pumpBar(tester, const TitleFilter(), onChanged: chosen.add);
      await tester.tap(find.text(l10n.filterMore));
      await tester.pump();

      for (final (chip, option) in [
        (l10n.filterDecade, l10n.filterDecadeBefore(1980)),
        (l10n.filterRuntime, l10n.filterRuntimeOver120),
        (l10n.filterAge, l10n.filterAgeUpTo(0)),
        (l10n.filterStudio, 'Pixar'),
      ]) {
        await tester.tap(find.text(chip));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(option));
        await tester.tap(find.text(option));
        await tester.pumpAndSettle();
      }

      expect(chosen, const [
        TitleFilter(decade: Decade.older),
        TitleFilter(runtime: MovieRuntime.over120),
        TitleFilter(maximumAge: MaximumAge.everyone),
        TitleFilter(studio: Studio.pixar),
      ]);
    });

    testWidgets('o foco deve passar para o primeiro filtro que apareceu', (
      tester,
    ) async {
      await pumpBar(tester, const TitleFilter());

      await tester.tap(find.text(l10n.filterMore));
      await tester.pumpAndSettle();

      expect(
        Focus.of(tester.element(find.text(l10n.filterDecade))).hasFocus,
        isTrue,
      );
    });
  });

  group('sem desenhos', () {
    final noAnimation = find.widgetWithText(
      FilterChip,
      lookupAppLocalizations(AppLocale.locale).filterNoAnimation,
    );

    testWidgets('deve estar à vista sem tocar em mais filtros', (tester) async {
      await pumpBar(tester, const TitleFilter());

      expect(noAnimation, findsOneWidget);
    });

    testWidgets('o toque deve ligar o sem desenhos', (tester) async {
      TitleFilter? chosen;
      await pumpBar(
        tester,
        const TitleFilter(country: OriginCountry.japan),
        onChanged: (filter) => chosen = filter,
      );

      await tester.tap(noAnimation);

      expect(
        chosen,
        const TitleFilter(country: OriginCountry.japan, noAnimation: true),
      );
    });

    testWidgets('ligado, o toque deve desligar o sem desenhos', (tester) async {
      TitleFilter? chosen;
      await pumpBar(
        tester,
        const TitleFilter(noAnimation: true),
        onChanged: (filter) => chosen = filter,
      );

      await tester.tap(noAnimation);

      expect(chosen, const TitleFilter());
    });

    testWidgets('ligado, o chip deve aparecer marcado', (tester) async {
      await pumpBar(tester, const TitleFilter(noAnimation: true));

      expect(tester.widget<FilterChip>(noAnimation).selected, isTrue);
    });

    testWidgets('na grade da Animação, não deve aparecer', (tester) async {
      await pumpBar(tester, const TitleFilter(), offersNoAnimation: false);

      expect(noAnimation, findsNothing);
    });

    testWidgets('ligado, deve ser acessível na fonte 2x em 320dp', (
      tester,
    ) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await pumpBar(tester, const TitleFilter(noAnimation: true));

      await expectAccessible(tester);
    });
  });

  group('sem desenhos ligado, em mais filtros', () {
    final l10n = lookupAppLocalizations(AppLocale.locale);

    Future<void> openSheet(WidgetTester tester, String chip) async {
      await pumpBar(tester, const TitleFilter(noAnimation: true));
      await tester.tap(find.text(l10n.filterMore));
      await tester.pumpAndSettle();
      await tester.tap(find.text(chip));
      await tester.pumpAndSettle();
    }

    testWidgets('o Anime não deve estar entre os temas', (tester) async {
      await openSheet(tester, l10n.filterTheme);

      expect(find.text(l10n.themeAnime), findsNothing);
    });

    testWidgets('os outros temas devem continuar', (tester) async {
      await openSheet(tester, l10n.filterTheme);

      expect(find.text(l10n.themeBook), findsOneWidget);
    });

    testWidgets('os estúdios de desenhos não devem estar na lista', (
      tester,
    ) async {
      await openSheet(tester, l10n.filterStudio);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              const [
                'DreamWorks',
                'Ghibli',
                'Illumination',
                'Pixar',
              ].any((name) => widget.data?.contains(name) ?? false),
        ),
        findsNothing,
      );
    });

    testWidgets('os outros estúdios devem continuar', (tester) async {
      await openSheet(tester, l10n.filterStudio);

      expect(find.text('A24'), findsOneWidget);
    });
  });
}
