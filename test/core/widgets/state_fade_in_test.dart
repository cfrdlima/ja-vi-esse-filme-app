import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/theme/app_motion.dart';
import 'package:ja_vi_esse_filme/core/widgets/state_fade_in.dart';

import '../../helpers/test_app.dart';

void main() {
  Widget box({bool reduceMotion = false}) => testApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: const Scaffold(body: StateFadeIn(child: Text('Estado'))),
      ),
    ),
  );

  Widget sliver() => testApp(
    home: const Scaffold(
      body: CustomScrollView(
        slivers: [
          StateFadeIn.sliver(sliver: SliverToBoxAdapter(child: Text('Grade'))),
        ],
      ),
    ),
  );

  double boxOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find.descendant(
          of: find.byType(StateFadeIn),
          matching: find.byType(FadeTransition),
        ),
      )
      .opacity
      .value;

  double sliverOpacity(WidgetTester tester) => tester
      .widget<SliverFadeTransition>(
        find.descendant(
          of: find.byType(StateFadeIn),
          matching: find.byType(SliverFadeTransition),
        ),
      )
      .opacity
      .value;

  double shiftOf(WidgetTester tester) => tester
      .widget<Transform>(
        find.descendant(
          of: find.byType(StateFadeIn),
          matching: find.byType(Transform),
        ),
      )
      .transform
      .getTranslation()
      .y;

  group('caixa', () {
    testWidgets('deve começar transparente', (tester) async {
      await tester.pumpWidget(box());

      expect(boxOpacity(tester), 0);
    });

    testWidgets('deve ficar opaco ao fim da duração média', (tester) async {
      await tester.pumpWidget(box());

      await tester.pump(AppMotion.medium);

      expect(boxOpacity(tester), 1);
    });

    testWidgets('deve começar deslocado para baixo até 12dp', (tester) async {
      await tester.pumpWidget(box());

      expect(shiftOf(tester), inExclusiveRange(0, 12.01));
    });

    testWidgets('deve terminar no lugar', (tester) async {
      await tester.pumpWidget(box());

      await tester.pump(AppMotion.medium);

      expect(shiftOf(tester), 0);
    });

    testWidgets('deve aparecer inteiro com o movimento reduzido', (
      tester,
    ) async {
      await tester.pumpWidget(box(reduceMotion: true));

      expect(boxOpacity(tester), 1);
    });

    testWidgets('deve aparecer no lugar com o movimento reduzido', (
      tester,
    ) async {
      await tester.pumpWidget(box(reduceMotion: true));

      expect(shiftOf(tester), 0);
    });

    testWidgets('deve terminar a entrada quando o movimento reduzido liga', (
      tester,
    ) async {
      await tester.pumpWidget(box());
      await tester.pump(AppMotion.short);

      await tester.pumpWidget(box(reduceMotion: true));

      expect(boxOpacity(tester), 1);
    });

    testWidgets('deve ser lido pelo leitor de tela desde o primeiro quadro', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(box());

      expect(find.bySemanticsLabel('Estado'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('sliver', () {
    testWidgets('deve começar transparente', (tester) async {
      await tester.pumpWidget(sliver());

      expect(sliverOpacity(tester), 0);
    });

    testWidgets('deve ficar opaco ao fim da duração média', (tester) async {
      await tester.pumpWidget(sliver());

      await tester.pump(AppMotion.medium);

      expect(sliverOpacity(tester), 1);
    });

    testWidgets('deve ser lido pelo leitor de tela desde o primeiro quadro', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(sliver());

      expect(find.bySemanticsLabel('Grade'), findsOneWidget);
      semantics.dispose();
    });
  });
}
