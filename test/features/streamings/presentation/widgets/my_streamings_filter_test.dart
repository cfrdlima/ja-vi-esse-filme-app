import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/my_streamings_notifier.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/widgets/my_streamings_filter.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_my_streamings_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  // Com a fonte de verdade: a dos testes é bem mais larga.
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await inter.load();
  });

  late MyStreamingsNotifier mine;
  late List<TitleFilter> changes;
  late Completer<void> picker;
  late int pickerOpened;

  Future<void> pumpChip(
    WidgetTester tester, {
    Set<int> chosen = const {},
    TitleFilter filter = const TitleFilter(),
    ValueNotifier<bool>? visible,
  }) async {
    mine = MyStreamingsNotifier(repository: FakeMyStreamingsRepository(chosen));
    addTearDown(mine.dispose);
    await mine.load();
    changes = [];
    picker = Completer<void>();
    pickerOpened = 0;
    var current = filter;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: mine,
        child: testApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (_, setState) => ValueListenableBuilder(
                valueListenable: visible ?? ValueNotifier(true),
                builder: (_, enabled, child) =>
                    TickerMode(enabled: enabled, child: child!),
                child: MyStreamingsFilter(
                  filter: current,
                  onChanged: (filter) {
                    changes.add(filter);
                    setState(() => current = filter);
                  },
                  onChoose: () {
                    pickerOpened++;
                    return picker.future;
                  },
                  builder: (chips) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      children: [
                        ...chips,
                        const Chip(label: Text('País')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('com serviços escolhidos, o toque deve ligar o filtro', (
    tester,
  ) async {
    await pumpChip(tester, chosen: {8});

    await tester.tap(find.byType(FilterChip));

    expect(
      [changes, pickerOpened],
      [
        const [
          TitleFilter(streamings: {8}),
        ],
        0,
      ],
    );
  });

  testWidgets('ligado, o toque deve desligar', (tester) async {
    await pumpChip(
      tester,
      chosen: {8},
      filter: const TitleFilter(streamings: {8}),
    );

    await tester.tap(find.byType(FilterChip));

    expect(changes, const [TitleFilter()]);
  });

  testWidgets('sem serviços, o toque deve abrir a escolha e depois ligar', (
    tester,
  ) async {
    await pumpChip(tester);

    await tester.tap(find.byType(FilterChip));
    await mine.toggle(119);
    picker.complete();
    await tester.pump();

    expect(
      [pickerOpened, changes],
      [
        1,
        const [
          TitleFilter(streamings: {119}),
        ],
      ],
    );
  });

  testWidgets('voltar sem escolher não deve ligar o filtro', (tester) async {
    await pumpChip(tester);

    await tester.tap(find.byType(FilterChip));
    picker.complete();
    await tester.pump();

    expect(changes, isEmpty);
  });

  testWidgets('mudar os serviços com o filtro ligado deve atualizar a grade', (
    tester,
  ) async {
    await pumpChip(
      tester,
      chosen: {8},
      filter: const TitleFilter(streamings: {8}),
    );

    await mine.toggle(119);
    await tester.pump();
    await tester.pump();

    expect(changes, const [
      TitleFilter(streamings: {8, 119}),
    ]);
  });

  testWidgets('com a aba escondida, várias marcas devem atualizar a grade uma '
      'vez só, na volta', (tester) async {
    final visible = ValueNotifier(false);
    addTearDown(visible.dispose);
    await pumpChip(
      tester,
      chosen: {8},
      filter: const TitleFilter(streamings: {8}),
      visible: visible,
    );
    for (final id in [119, 337]) {
      await mine.toggle(id);
      await tester.pump();
      await tester.pump();
    }
    final whileHidden = changes.length;

    visible.value = true;
    await tester.pump();
    await tester.pump();

    expect(
      [whileHidden, changes],
      [
        0,
        const [
          TitleFilter(streamings: {8, 119, 337}),
        ],
      ],
    );
  });

  testWidgets('voltar de "Trocar serviços" com um serviço novo deve atualizar '
      'uma vez só', (tester) async {
    await pumpChip(
      tester,
      chosen: {8},
      filter: const TitleFilter(streamings: {8}),
    );

    await tester.tap(find.text('Trocar serviços'));
    await mine.toggle(119);
    picker.complete();
    await tester.pumpAndSettle();

    expect(
      [pickerOpened, changes],
      [
        1,
        const [
          TitleFilter(streamings: {8, 119}),
        ],
      ],
    );
  });

  testWidgets('voltar de "Trocar serviços" sem mudar nada não deve atualizar', (
    tester,
  ) async {
    await pumpChip(
      tester,
      chosen: {8},
      filter: const TitleFilter(streamings: {8}),
    );

    await tester.tap(find.text('Trocar serviços'));
    picker.complete();
    await tester.pumpAndSettle();

    expect([pickerOpened, changes], [1, isEmpty]);
  });

  testWidgets('desligado, "Trocar serviços" deve abrir a escolha sem ligar o '
      'filtro', (tester) async {
    await pumpChip(tester, chosen: {8});

    await tester.tap(find.text('Trocar serviços'));
    await mine.toggle(119);
    picker.complete();
    await tester.pumpAndSettle();

    expect([pickerOpened, changes], [1, isEmpty]);
  });

  testWidgets('sem serviços escolhidos, não deve oferecer "Trocar serviços"', (
    tester,
  ) async {
    await pumpChip(tester);

    expect(find.text('Trocar serviços'), findsNothing);
  });

  testWidgets('sem caber ao lado do chip, "Trocar serviços" deve dividir a '
      'linha com o próximo filtro', (tester) async {
    useNarrowPhone(tester);
    await pumpChip(tester, chosen: {8});

    double centerOf(String label) => tester.getCenter(find.text(label)).dy;
    expect(
      centerOf('Trocar serviços'),
      allOf(greaterThan(centerOf('Meus streamings')), centerOf('País')),
    );
  });

  testWidgets('sem serviços na volta, o foco do botão que some deve ir para o '
      'chip', (tester) async {
    await pumpChip(tester, chosen: {8});
    Focus.of(tester.element(find.text('Trocar serviços'))).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await mine.toggle(8);
    await tester.pump();
    picker.complete();
    await tester.pumpAndSettle();

    expect(
      Focus.of(tester.element(find.text('Meus streamings'))).hasPrimaryFocus,
      isTrue,
    );
  });

  testWidgets('desmarcar todos os serviços deve desligar o filtro', (
    tester,
  ) async {
    await pumpChip(
      tester,
      chosen: {8},
      filter: const TitleFilter(streamings: {8}),
    );

    await mine.toggle(8);
    await tester.pump();
    await tester.pump();

    expect(changes, const [TitleFilter()]);
  });

  for (final (font, setUpFont) in [
    ('normal', (WidgetTester _) {}),
    ('2x', useLargeFont),
  ]) {
    testWidgets('deve ser acessível em 320dp com a fonte $font', (
      tester,
    ) async {
      useNarrowPhone(tester);
      setUpFont(tester);
      await pumpChip(
        tester,
        chosen: {8},
        filter: const TitleFilter(streamings: {8}),
      );

      await expectAccessible(tester);
    });
  }
}
