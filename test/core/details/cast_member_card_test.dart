import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/cast_member.dart';
import 'package:ja_vi_esse_filme/core/details/cast_member_card.dart';
import 'package:ja_vi_esse_filme/core/theme/app_sizes.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required VoidCallback onTap,
    String character = 'Clara',
  }) => tester.pumpWidget(
    testApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topLeft,
            child: CastMemberCard(
              member: CastMember(
                id: 1,
                name: 'Sônia Braga',
                character: character,
              ),
              onTap: onTap,
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('deve abrir a pessoa ao tocar no cartão', (tester) async {
    var taps = 0;
    await pumpCard(tester, onTap: () => taps++);

    await tester.tap(find.text('Sônia Braga'));

    expect(taps, 1);
  });

  testWidgets('deve ser um botão só para o leitor de tela', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpCard(tester, onTap: () => taps++);

    final card = find.semantics.byLabel('Sônia Braga, Clara');
    tester.semantics.tap(card);

    expect(card.evaluate().single, isSemantics(isButton: true));
    expect(taps, 1);
    semantics.dispose();
  });

  // O cartão mais alto dita a altura da fileira inteira: um personagem
  // em duas linhas abre um vão embaixo de todos os outros (sessão 064).
  testWidgets('deve mostrar o personagem numa linha só', (tester) async {
    const long = 'Gurney Halleck (voz) e o narrador da história';
    await pumpCard(tester, onTap: () {}, character: 'Clara');
    final oneLine = tester.getSize(find.text('Clara')).height;

    await pumpCard(tester, onTap: () {}, character: long);

    expect(tester.getSize(find.text(long)).height, oneLine);
  });

  testWidgets('deve ler o personagem inteiro no leitor de tela', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpCard(
      tester,
      onTap: () {},
      character: 'Gurney Halleck (voz) e o narrador da história',
    );

    expect(
      find.semantics.byLabel(
        'Sônia Braga, Gurney Halleck (voz) e o narrador da história',
      ),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpCard(tester, onTap: () {});

    await expectAccessible(tester);
  });

  const member = CastMember(
    id: 1,
    name: 'Fernando Meirelles',
    character: 'Himself',
  );

  Future<double> cardWidth(WidgetTester tester, TextScaler scaler) async {
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: scaler),
        child: testApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: CastMemberCard(member: member, onTap: () {}),
          ),
        ),
      ),
    );
    return tester.getSize(find.byType(CastMemberCard)).width;
  }

  testWidgets('deve ter a largura do design com a fonte padrão', (
    tester,
  ) async {
    expect(
      await cardWidth(tester, TextScaler.noScaling),
      AppSizes.castPhotoWidth,
    );
  });

  // Com a largura fixa, o nome quebrava no meio da palavra na fonte grande.
  testWidgets('deve crescer junto com a fonte grande', (tester) async {
    expect(
      await cardWidth(tester, const TextScaler.linear(1.5)),
      AppSizes.castPhotoWidth * 1.5,
    );
  });

  // O Android 14 escala a fonte de forma não linear: o texto pequeno cresce
  // 1,5x, e um "tamanho" de 96 quase não cresce.
  testWidgets('deve crescer na escala do texto do nome na escala não linear', (
    tester,
  ) async {
    expect(
      await cardWidth(tester, const _NonLinearScaler()),
      AppSizes.castPhotoWidth * 1.5,
    );
  });
}

/// Escala 1,5x até 20, e nada acima disso, como a do Android em fonte grande
/// (de forma simplificada).
class _NonLinearScaler extends TextScaler {
  const _NonLinearScaler();

  @override
  double scale(double fontSize) => fontSize <= 20 ? fontSize * 1.5 : fontSize;

  @override
  double get textScaleFactor => 1.5;

  @override
  TextScaler clamp({double minScaleFactor = 0, double maxScaleFactor = 1}) =>
      this;
}
