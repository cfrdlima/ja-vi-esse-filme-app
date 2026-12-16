import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/widgets/filter_chip_menu.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  late List<int?> chosen;

  setUp(() => chosen = []);

  Future<void> pumpMenu(WidgetTester tester, {int? selected}) =>
      tester.pumpWidget(
        testApp(
          home: Scaffold(
            body: FilterChipMenu<int>(
              title: 'Nota',
              anyLabel: 'Qualquer nota',
              options: const [6, 7],
              selected: selected,
              labelOf: (value) => 'Nota $value ou mais',
              onSelected: chosen.add,
            ),
          ),
        ),
      );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byType(FilterChip));
    await tester.pumpAndSettle();
  }

  testWidgets('sem escolha, o chip deve mostrar o nome do filtro', (
    tester,
  ) async {
    await pumpMenu(tester);

    expect(find.widgetWithText(FilterChip, 'Nota'), findsOneWidget);
  });

  testWidgets('com escolha, o chip deve mostrar o valor e ficar marcado', (
    tester,
  ) async {
    await pumpMenu(tester, selected: 7);

    final chip = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Nota 7 ou mais'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('com escolha, o leitor de tela deve ouvir o nome do filtro', (
    tester,
  ) async {
    await pumpMenu(tester, selected: 7);

    expect(find.bySemanticsLabel('Nota: Nota 7 ou mais'), findsOneWidget);
  });

  testWidgets('tocar numa opção deve avisar e fechar a folha', (tester) async {
    await pumpMenu(tester);
    await open(tester);

    await tester.tap(find.text('Nota 6 ou mais'));
    await tester.pumpAndSettle();

    expect((chosen.single, find.byType(BottomSheet).evaluate().length), (6, 0));
  });

  testWidgets('"Qualquer nota" deve tirar o filtro', (tester) async {
    await pumpMenu(tester, selected: 7);
    await open(tester);

    await tester.tap(find.text('Qualquer nota'));
    await tester.pumpAndSettle();

    expect(chosen, [null]);
  });

  testWidgets('fechar a folha sem escolher não deve mudar nada', (
    tester,
  ) async {
    await pumpMenu(tester, selected: 7);
    await open(tester);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(chosen, isEmpty);
  });

  testWidgets('a folha deve marcar a opção escolhida', (tester) async {
    await pumpMenu(tester, selected: 7);
    await open(tester);

    expect(
      [
        for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
          tile.selected,
      ],
      [false, false, true],
    );
  });

  testWidgets('a folha deve ser acessível com a fonte 2x em 320dp', (
    tester,
  ) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpMenu(tester, selected: 7);
    await open(tester);

    await expectAccessible(tester);
  });
}
