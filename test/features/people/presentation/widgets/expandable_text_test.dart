import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/people/presentation/widgets/expandable_text.dart';

import '../../../../helpers/test_app.dart';

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await inter.load();
  });

  // Com o negrito do sistema, o texto fica mais largo: cinco linhas na fonte
  // normal podem virar seis na tela.
  testWidgets('deve oferecer "Ler mais" sempre que o texto em negrito é '
      'cortado', (tester) async {
    for (var words = 1; words < 60; words++) {
      await tester.pumpWidget(
        testApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(boldText: true),
              child: Scaffold(
                body: SizedBox(
                  width: 300,
                  child: ExpandableText(text: 'cinema ' * words),
                ),
              ),
            ),
          ),
        ),
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('cinema ' * words),
          matching: find.byType(RichText),
        ),
      );

      expect(
        find.text('Ler mais').evaluate().isNotEmpty,
        paragraph.didExceedMaxLines,
        reason: '$words palavras',
      );
    }
  });
}
