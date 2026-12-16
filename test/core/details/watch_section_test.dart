import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/watch_options.dart';
import 'package:ja_vi_esse_filme/core/details/watch_section.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);

  // Sem logo nos testes com mais de um quadro: com URL, o
  // `cached_network_image` pede o `path_provider`, que não existe no teste
  // (decisão 020).
  const netflix = WatchProvider(id: 8, name: 'Netflix');
  const max = WatchProvider(id: 1899, name: 'Max');
  const apple = WatchProvider(id: 2, name: 'Apple TV');
  const longName = WatchProvider(
    id: 9,
    name: 'Paramount Plus Premium Amazon Channel Sem Anúncios',
  );

  Future<void> pumpSection(WidgetTester tester, WatchOptions options) =>
      tester.pumpWidget(
        testApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: WatchSection(options: options),
            ),
          ),
        ),
      );

  testWidgets('deve mostrar só os grupos com serviço, na ordem do design', (
    tester,
  ) async {
    await pumpSection(
      tester,
      WatchOptions(subscription: const [netflix], rentOrBuy: const [apple]),
    );

    expect(tester.widgetList<Text>(find.byType(Text)).map((t) => t.data), [
      l10n.detailsWatchTitle,
      l10n.watchSubscription,
      'Netflix',
      l10n.watchRentOrBuy,
      'Apple TV',
      l10n.watchSource,
    ]);
  });

  testWidgets('deve pôr o grupo de graça entre a assinatura e o aluguel', (
    tester,
  ) async {
    await pumpSection(
      tester,
      WatchOptions(
        subscription: const [netflix],
        free: const [max],
        rentOrBuy: const [apple],
      ),
    );

    final labels = [
      l10n.watchSubscription,
      l10n.watchFree,
      l10n.watchRentOrBuy,
    ];
    expect(
      tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .where(labels.contains),
      labels,
    );
  });

  testWidgets('deve afastar os grupos mais que as linhas de um grupo', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await pumpSection(
      tester,
      WatchOptions(
        subscription: const [netflix, longName],
        rentOrBuy: const [apple],
      ),
    );

    double gap(Finder above, Finder below) =>
        tester.getTopLeft(below).dy - tester.getBottomLeft(above).dy;
    // O nome comprido é mais alto que o logo, e por isso dá a altura da linha.
    final secondLine = find.text(longName.name);
    expect(
      gap(secondLine, find.text(l10n.watchRentOrBuy)),
      greaterThan(gap(find.byType(ClipRRect).first, secondLine)),
    );
  });

  testWidgets('deve pedir o logo do serviço ao TMDB', (tester) async {
    await pumpSection(
      tester,
      WatchOptions(
        subscription: const [
          WatchProvider(id: 8, name: 'Netflix', logoPath: '/netflix.jpg'),
        ],
      ),
    );

    expect(
      tester
          .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
          .imageUrl,
      'https://image.tmdb.org/t/p/w92/netflix.jpg',
    );
  });

  testWidgets('deve mostrar os serviços de graça', (tester) async {
    await pumpSection(tester, WatchOptions(free: const [netflix]));

    expect(find.text(l10n.watchFree), findsOneWidget);
  });

  testWidgets('deve desenhar um ícone no lugar do logo que falta', (
    tester,
  ) async {
    await pumpSection(tester, WatchOptions(subscription: const [netflix]));

    expect(find.byIcon(Icons.live_tv), findsOneWidget);
  });

  testWidgets('deve ler o grupo e os serviços num nó só', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSection(tester, WatchOptions(subscription: const [netflix, max]));

    expect(
      find.bySemanticsLabel('${l10n.watchSubscription}: Netflix, Max'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('deve marcar o título da seção como cabeçalho', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSection(tester, WatchOptions(subscription: const [netflix]));

    expect(
      tester.getSemantics(find.text(l10n.detailsWatchTitle)),
      matchesSemantics(label: l10n.detailsWatchTitle, isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('deve caber no celular estreito com a fonte grande', (
    tester,
  ) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpSection(
      tester,
      WatchOptions(
        subscription: const [netflix, longName],
        rentOrBuy: const [apple, longName],
      ),
    );

    await expectAccessible(tester);
  });
}
