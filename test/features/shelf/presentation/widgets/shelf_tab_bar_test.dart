import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

  Future<void> pumpTabs(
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
  }

  /// Os nomes que não cabem na aba, que o `TabBar` corta sem acusar overflow.
  List<String> cutLabels(WidgetTester tester) => [
    for (final label in tester.renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.byType(TabBar),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is RichText &&
              widget.text.toPlainText().runes.every((rune) => rune < 0xE000),
        ),
      ),
    ))
      if (label.getMaxIntrinsicWidth(double.infinity) > label.size.width + 0.5)
        label.text.toPlainText(),
  ];

  double labelHeight(WidgetTester tester) =>
      tester.getSize(find.text('Favoritos')).height;

  // Uma aba escondida pela rolagem, ou um nome cortado, passa despercebido
  // por quem tem pouca prática (decisão 025).
  for (final width in [320.0, 360.0, 412.0]) {
    for (final fontScale in [1.0, 1.3, 2.0]) {
      for (final boldText in [false, true]) {
        final bold = boldText ? ' em negrito' : '';
        testWidgets('deve mostrar as quatro abas inteiras em $width dp com a '
            'fonte ${fontScale}x$bold', (tester) async {
          await pumpTabs(
            tester,
            width: width,
            fontScale: fontScale,
            boldText: boldText,
          );

          expect(
            (
              tester.widget<TabBar>(find.byType(TabBar)).isScrollable,
              cutLabels(tester).join(', '),
            ),
            (false, ''),
          );
        });
      }
    }
  }

  testWidgets('o nome deve crescer com a fonte até onde couber', (
    tester,
  ) async {
    await pumpTabs(tester, width: 412);
    final normal = labelHeight(tester);

    await pumpTabs(tester, width: 412, fontScale: 2);

    expect(labelHeight(tester), greaterThan(normal * 1.2));
  });
}
