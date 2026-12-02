import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/data/gateways/crashlytics_gateway.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/data/repositories/crashlytics_reporting_repository.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/domain/entities/crash_report.dart';

final class _FakeCrashlyticsGateway implements CrashlyticsGateway {
  _FakeCrashlyticsGateway({this.isCollectionEnabled = false});

  @override
  bool isCollectionEnabled;

  final List<String> calls = [];
  Object? failure;

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    calls.add('setCollectionEnabled($enabled)');
    _throwIfFailing();
    isCollectionEnabled = enabled;
  }

  @override
  Future<void> deleteUnsentReports() async {
    calls.add('deleteUnsentReports');
    _throwIfFailing();
  }

  @override
  Future<void> recordFatal({
    required String message,
    required String stack,
  }) async {
    calls.add('recordFatal($message, $stack)');
    _throwIfFailing();
  }

  void _throwIfFailing() {
    final failure = this.failure;
    if (failure != null) throw failure;
  }
}

void main() {
  late _FakeCrashlyticsGateway gateway;

  setUp(() => gateway = _FakeCrashlyticsGateway());

  test('deve ler o consentimento gravado pelo SDK', () {
    gateway.isCollectionEnabled = true;

    final repository = CrashlyticsReportingRepository(gateway);

    expect(repository.isEnabled, isTrue);
  });

  test('deve descartar o que foi guardado antes de ligar o envio', () async {
    final repository = CrashlyticsReportingRepository(gateway);

    await repository.enable();

    expect(gateway.calls, [
      'deleteUnsentReports',
      'setCollectionEnabled(true)',
    ]);
  });

  test('deve ficar ligado depois de ligar o envio', () async {
    final repository = CrashlyticsReportingRepository(gateway);

    await repository.enable();

    expect(repository.isEnabled, isTrue);
  });

  test('deve desligar o envio e descartar o que não saiu', () async {
    gateway.isCollectionEnabled = true;
    final repository = CrashlyticsReportingRepository(gateway);

    await repository.disable();

    expect(gateway.calls, [
      'setCollectionEnabled(false)',
      'deleteUnsentReports',
    ]);
  });

  test('deve parar de enviar assim que o envio for desligado', () async {
    gateway.isCollectionEnabled = true;
    final repository = CrashlyticsReportingRepository(gateway);

    await repository.disable();

    expect(repository.isEnabled, isFalse);
  });

  test('deve continuar desligado se ligar falhar', () async {
    final repository = CrashlyticsReportingRepository(gateway);
    gateway.failure = Exception('sdk');

    await repository.enable().catchError((Object _) {});

    expect(repository.isEnabled, isFalse);
  });

  test('deve traduzir a falha do SDK ao ligar em falha tipada', () {
    final repository = CrashlyticsReportingRepository(gateway);
    gateway.failure = Exception('sdk');

    expect(repository.enable(), throwsA(isA<UnexpectedFailure>()));
  });

  test('deve parar de enviar mesmo se o SDK falhar ao desligar', () async {
    gateway.isCollectionEnabled = true;
    final repository = CrashlyticsReportingRepository(gateway);
    gateway.failure = Exception('sdk');

    await repository.disable().catchError((Object _) {});

    expect(repository.isEnabled, isFalse);
  });

  test('deve traduzir a falha do SDK ao desligar em falha tipada', () {
    gateway.isCollectionEnabled = true;
    final repository = CrashlyticsReportingRepository(gateway);
    gateway.failure = Exception('sdk');

    expect(repository.disable(), throwsA(isA<UnexpectedFailure>()));
  });

  test('deve registrar o relatório como falha fatal', () async {
    final repository = CrashlyticsReportingRepository(gateway);

    await repository.record(const CrashReport(message: 'erro', stack: '#0'));

    expect(gateway.calls, ['recordFatal(erro, #0)']);
  });
}
