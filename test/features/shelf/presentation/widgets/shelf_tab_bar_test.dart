import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/widgets/shelf_tab_bar.dart';

import '../../../../helpers/test_app.dart';

void main() {
  // Com a fonte de verdade: a dos testes é bem mais larga, e a conta de
  // caber ou não num celular não valeria.
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await inter.load();
  });

  Future<bool> scrolls(
    WidgetTester tester, {
    required double width,
    double fontScale = 1,
    bool boldText = false,
  }) async {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(fontScale),
              boldText: boldText,
            ),
            child: const DefaultTabController(
              length: 4,
              child: Scaffold(body: ShelfTabBar(kind: MediaKind.movies)),
            ),
          ),
        ),
      ),
    );
    return tester.widget<TabBar>(find.byType(TabBar)).isScrollable;
  }

  for (final width in [320.0, 360.0, 412.0]) {
    testWidgets('deve caber sem rolar na fonte normal em $width dp', (
      tester,
    ) async {
      expect(await scrolls(tester, width: width), isFalse);
    });
  }

  testWidgets('deve rolar com a fonte 2x num celular', (tester) async {
    expect(await scrolls(tester, width: 360, fontScale: 2), isTrue);
  });

  // "Quero ver" cabe por menos de 1 dp nesta fonte, e o negrito o corta.
  testWidgets('deve contar o texto em negrito do Android ao medir', (
    tester,
  ) async {
    expect(
      await scrolls(tester, width: 360, fontScale: 1.22, boldText: true),
      isTrue,
    );
  });
}
