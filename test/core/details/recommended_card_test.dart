import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/recommended_card.dart';
import 'package:ja_vi_esse_filme/core/theme/app_sizes.dart';
import 'package:ja_vi_esse_filme/core/widgets/title_poster.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  const longTitle =
      'O Senhor dos Anéis: A Sociedade do Anel, Versão Estendida em Dois Atos';

  Future<void> pumpCard(
    WidgetTester tester, {
    String title = 'Duna',
    VoidCallback? onTap,
  }) => tester.pumpWidget(
    testApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topLeft,
            child: RecommendedCard(
              title: title,
              poster: const TitlePoster(
                posterPath: null,
                label: 'pôster',
                placeholderIcon: Icons.movie_outlined,
              ),
              onTap: onTap ?? () {},
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('deve mostrar o nome do título abaixo do pôster', (tester) async {
    await pumpCard(tester);

    expect(
      tester.getTopLeft(find.text('Duna')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(TitlePoster)).dy),
    );
  });

  testWidgets('deve abrir ao tocar no pôster', (tester) async {
    var taps = 0;
    await pumpCard(tester, onTap: () => taps++);

    await tester.tapAt(tester.getCenter(find.byType(TitlePoster)));

    expect(taps, 1);
  });

  testWidgets('deve abrir ao tocar no nome', (tester) async {
    var taps = 0;
    await pumpCard(tester, onTap: () => taps++);

    await tester.tapAt(tester.getCenter(find.text('Duna')));

    expect(taps, 1);
  });

  testWidgets('deve ser um botão só para o leitor de tela', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCard(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Duna')),
      isSemantics(label: 'Duna', isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('pôster'), findsNothing);
    semantics.dispose();
  });

  testWidgets('deve abrir pelo toque do leitor de tela', (tester) async {
    var taps = 0;
    final semantics = tester.ensureSemantics();
    await pumpCard(tester, onTap: () => taps++);

    tester.semantics.tap(find.semantics.byLabel('Duna'));

    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('deve crescer com a fonte do sistema', (tester) async {
    useLargeFont(tester);
    await pumpCard(tester);

    expect(
      tester.getSize(find.byType(TitlePoster)).width,
      AppSizes.recommendedPosterWidth * 2,
    );
  });

  testWidgets('deve ser acessível com nome longo e fonte 2x em 320dp', (
    tester,
  ) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpCard(tester, title: longTitle);

    await expectAccessible(tester);
  });
}
