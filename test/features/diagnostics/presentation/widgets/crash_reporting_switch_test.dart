import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/presentation/state/crash_reporting_consent_notifier.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/presentation/widgets/crash_reporting_switch.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_crash_reporting_repository.dart';
import '../../../../helpers/test_app.dart';

const _failure = UnexpectedFailure('crashlytics: teste');

void main() {
  late FakeCrashReportingRepository repository;

  setUp(() => repository = FakeCrashReportingRepository());

  Future<void> pumpSwitch(WidgetTester tester) async {
    final notifier = CrashReportingConsentNotifier(repository: repository);
    addTearDown(notifier.dispose);
    await tester.pumpWidget(
      testApp(
        home: ChangeNotifierProvider.value(
          value: notifier,
          // Margem da tela real: a guideline de alvo ignora o que encosta na
          // borda (decisão 020).
          child: Scaffold(
            body: ListView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              children: const [CrashReportingSwitch()],
            ),
          ),
        ),
      ),
    );
  }

  bool switchValue(WidgetTester tester) =>
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

  testWidgets('deve começar desligado', (tester) async {
    await pumpSwitch(tester);

    expect(switchValue(tester), isFalse);
  });

  testWidgets('deve explicar o que é enviado', (tester) async {
    await pumpSwitch(tester);

    expect(
      find.textContaining(
        'Não vão nome, e-mail nem os filmes e as séries marcados',
      ),
      findsOneWidget,
    );
  });

  // Consentimento específico da transferência internacional (LGPD, art. 33,
  // VIII): o aviso fica no próprio switch.
  testWidgets('deve avisar que os dados saem do Brasil', (tester) async {
    await pumpSwitch(tester);

    expect(find.textContaining('fora do Brasil'), findsOneWidget);
  });

  testWidgets('deve ligar o envio ao tocar', (tester) async {
    await pumpSwitch(tester);

    await tester.tap(find.text('Enviar relatórios de erro'));
    await tester.pump();

    expect(repository.isEnabled, isTrue);
  });

  testWidgets('deve desligar o envio ao tocar ligado', (tester) async {
    repository.isEnabled = true;
    await pumpSwitch(tester);

    await tester.tap(find.text('Enviar relatórios de erro'));
    await tester.pump();

    expect(repository.isEnabled, isFalse);
  });

  testWidgets('deve bloquear o toque enquanto grava', (tester) async {
    repository = _SlowRepository();
    await pumpSwitch(tester);

    await tester.tap(find.text('Enviar relatórios de erro'));
    await tester.pump();

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).onChanged,
      isNull,
    );
  });

  testWidgets('deve mostrar o erro quando não grava', (tester) async {
    repository.failure = _failure;
    await pumpSwitch(tester);

    await tester.tap(find.text('Enviar relatórios de erro'));
    await tester.pump();

    expect(find.text('Não foi possível salvar a sua escolha.'), findsOneWidget);
  });

  testWidgets('deve repetir o pedido ao tentar de novo', (tester) async {
    repository.failure = _failure;
    await pumpSwitch(tester);
    await tester.tap(find.text('Enviar relatórios de erro'));
    await tester.pump();
    repository.failure = null;

    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();

    expect(repository.isEnabled, isTrue);
  });

  group('acessibilidade em 320dp', () {
    testWidgets('deve passar com a fonte normal', (tester) async {
      useNarrowPhone(tester);
      await pumpSwitch(tester);

      await expectAccessible(tester);
    });

    testWidgets('deve passar com a fonte 2x', (tester) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await pumpSwitch(tester);

      await expectAccessible(tester);
    });

    testWidgets('deve passar com o erro e a fonte 2x', (tester) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      repository.failure = _failure;
      await pumpSwitch(tester);
      await tester.tap(find.text('Enviar relatórios de erro'));
      await tester.pump();

      await expectAccessible(tester);
    });
  });
}

/// Fica gravando até o teste acabar.
final class _SlowRepository extends FakeCrashReportingRepository {
  @override
  Future<void> enable() => Completer<void>().future;
}
