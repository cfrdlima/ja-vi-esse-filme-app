import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/watch_options.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/widgets/list_rows_skeleton.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/screens/streamings_screen.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/my_streamings_notifier.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/streaming_services_notifier.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_my_streamings_repository.dart';
import '../../../../helpers/fake_streaming_services_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  const services = [
    WatchProvider(id: 8, name: 'Netflix'),
    WatchProvider(id: 9, name: 'Paramount Plus Premium Amazon Channel'),
  ];
  late FakeStreamingServicesRepository repository;
  late FakeMyStreamingsRepository mine;

  setUp(() {
    repository = FakeStreamingServicesRepository();
    mine = FakeMyStreamingsRepository({8});
  });

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final notifier = MyStreamingsNotifier(repository: mine);
            unawaited(notifier.load());
            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = StreamingServicesNotifier(repository: repository);
            unawaited(notifier.load());
            return notifier;
          },
        ),
      ],
      child: testApp(home: const StreamingsScreen()),
    ),
  );

  Future<void> pumpLoaded(WidgetTester tester) async {
    await pumpScreen(tester);
    repository.complete(services);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('deve mostrar o skeleton enquanto carrega', (tester) async {
    await pumpScreen(tester);

    expect(find.byType(ListRowsSkeleton), findsOneWidget);
  });

  testWidgets('deve avisar quando não há serviços', (tester) async {
    await pumpScreen(tester);
    repository.complete(const []);
    await tester.pump();

    expect(find.text(l10n.streamingsEmpty), findsOneWidget);
  });

  testWidgets('deve pedir de novo depois do erro', (tester) async {
    await pumpScreen(tester);
    repository.fail(const NetworkFailure());
    await tester.pump();

    await tester.tap(find.byType(RetryButton));
    await tester.pump();

    expect(repository.requests, 2);
  });

  testWidgets('deve mostrar marcados os serviços já escolhidos', (
    tester,
  ) async {
    await pumpLoaded(tester);

    expect(
      [
        for (final tile in tester.widgetList<CheckboxListTile>(
          find.byType(CheckboxListTile),
        ))
          tile.value,
      ],
      [true, false],
    );
  });

  testWidgets('o toque deve marcar e guardar', (tester) async {
    await pumpLoaded(tester);

    await tester.tap(find.text(services.last.name));
    await tester.pump();

    expect(mine.saved, {8, 9});
  });

  testWidgets('deve avisar quando não conseguiu guardar', (tester) async {
    await pumpLoaded(tester);
    mine.failSaves = true;

    await tester.tap(find.text(services.last.name));
    await tester.pump();
    await tester.pump();

    expect(find.text(l10n.streamingsSaveFailed), findsOneWidget);
  });

  testWidgets('deve dar o crédito ao JustWatch', (tester) async {
    await pumpLoaded(tester);

    expect(find.text(l10n.watchSource), findsOneWidget);
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpLoaded(tester);

    await expectAccessible(tester);
  });

  testWidgets('deve dizer que a escolha vale na Buscar e no sorteio', (
    tester,
  ) async {
    await pumpLoaded(tester);

    expect(find.textContaining('Na Buscar e no sorteio'), findsOneWidget);
  });
}
