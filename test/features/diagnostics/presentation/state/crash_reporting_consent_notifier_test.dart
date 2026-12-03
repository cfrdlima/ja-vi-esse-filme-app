import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/presentation/state/crash_reporting_consent_notifier.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/presentation/state/crash_reporting_consent_state.dart';

import '../../../../helpers/fake_crash_reporting_repository.dart';

const _failure = UnexpectedFailure('crashlytics: teste');

void main() {
  late FakeCrashReportingRepository repository;
  late CrashReportingConsentNotifier notifier;

  setUp(() {
    repository = FakeCrashReportingRepository();
    notifier = CrashReportingConsentNotifier(repository: repository);
  });

  tearDown(() => notifier.dispose());

  test('deve começar com o valor gravado no repositório', () {
    final enabled = FakeCrashReportingRepository(isEnabled: true);

    final notifier = CrashReportingConsentNotifier(repository: enabled);
    addTearDown(notifier.dispose);

    expect(
      notifier.state,
      isA<ConsentReady>().having((s) => s.enabled, 'enabled', true),
    );
  });

  test('deve ligar o envio', () async {
    await notifier.enable();

    expect(
      notifier.state,
      isA<ConsentReady>().having((s) => s.enabled, 'enabled', true),
    );
  });

  test('deve mostrar o valor pedido enquanto grava', () {
    final slow = _SlowRepository();
    final notifier = CrashReportingConsentNotifier(repository: slow);
    addTearDown(notifier.dispose);

    unawaited(notifier.enable());

    expect(
      notifier.state,
      isA<ConsentSaving>().having((s) => s.enabled, 'enabled', true),
    );
  });

  test('deve avisar quem ouve a cada mudança', () async {
    var notified = 0;
    notifier.addListener(() => notified++);

    await notifier.enable();

    expect(notified, 2);
  });

  test('deve continuar desligado se ligar falhar', () async {
    repository.failure = _failure;

    await notifier.enable();

    expect(
      notifier.state,
      isA<ConsentSaveFailed>()
          .having((s) => s.enabled, 'enabled', false)
          .having((s) => s.requested, 'requested', true),
    );
  });

  test('deve repetir o pedido que falhou ao tentar de novo', () async {
    repository.failure = _failure;
    await notifier.enable();
    repository.failure = null;

    await notifier.retry();

    expect(
      notifier.state,
      isA<ConsentReady>().having((s) => s.enabled, 'enabled', true),
    );
  });

  test('deve desligar o envio', () async {
    repository.isEnabled = true;

    await notifier.disable();

    expect(
      notifier.state,
      isA<ConsentReady>().having((s) => s.enabled, 'enabled', false),
    );
  });

  // O SDK continua ligado e voltaria ligado na próxima abertura: o switch
  // não pode dizer que a revogação valeu.
  test('deve mostrar ligado se desligar falhar', () async {
    repository
      ..isEnabled = true
      ..failure = _failure;
    final notifier = CrashReportingConsentNotifier(repository: repository);
    addTearDown(notifier.dispose);

    await notifier.disable();

    expect(
      notifier.state,
      isA<ConsentSaveFailed>()
          .having((s) => s.enabled, 'enabled', true)
          .having((s) => s.requested, 'requested', false),
    );
  });

  test('deve tratar um erro inesperado como falha ao gravar', () async {
    repository.failure = StateError('inesperado');

    await notifier.enable();

    expect(notifier.state, isA<ConsentSaveFailed>());
  });

  test('não deve avisar ninguém depois do dispose', () async {
    final slow = Completer<void>();
    final notifier = CrashReportingConsentNotifier(
      repository: _ControlledRepository(slow.future),
    );
    unawaited(notifier.enable());

    notifier.dispose();
    slow.complete();

    await expectLater(pumpEventQueue(), completes);
  });
}

/// Fica gravando até o teste acabar.
final class _SlowRepository extends FakeCrashReportingRepository {
  @override
  Future<void> enable() => Completer<void>().future;
}

/// Termina de gravar quando o teste mandar.
final class _ControlledRepository extends FakeCrashReportingRepository {
  _ControlledRepository(this._done);

  final Future<void> _done;

  @override
  Future<void> enable() => _done;
}
