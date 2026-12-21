import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/my_streamings_notifier.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/widgets/my_streamings_chip.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_my_streamings_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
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
                child: MyStreamingsChip(
                  filter: current,
                  onChanged: (filter) {
                    changes.add(filter);
                    setState(() => current = filter);
                  },
                  onChoose: () {
                    pickerOpened++;
                    return picker.future;
                  },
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

  testWidgets('ligado, "Trocar serviços" deve abrir a escolha sem mexer no '
      'filtro', (tester) async {
    await pumpChip(
      tester,
      chosen: {8},
      filter: const TitleFilter(streamings: {8}),
    );

    await tester.tap(find.text('Trocar serviços'));

    expect([pickerOpened, changes], [1, isEmpty]);
  });

  testWidgets('desligado, não deve oferecer "Trocar serviços"', (tester) async {
    await pumpChip(tester, chosen: {8});

    expect(find.text('Trocar serviços'), findsNothing);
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

  testWidgets('ligado, deve ser acessível com fonte 2x em 320dp', (
    tester,
  ) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpChip(
      tester,
      chosen: {8},
      filter: const TitleFilter(streamings: {8}),
    );

    await expectAccessible(tester);
  });
}
