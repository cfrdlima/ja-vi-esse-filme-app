import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/domain/entities/crash_report.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/domain/usecases/report_unhandled_error.dart';

import '../../../../helpers/fake_crash_reporting_repository.dart';

void main() {
  late FakeCrashReportingRepository repository;
  late ReportUnhandledError report;

  setUp(() {
    repository = FakeCrashReportingRepository();
    report = ReportUnhandledError(
      repository,
      redact: (text) => text.replaceAll('abc123', '***'),
    );
  });

  test('não deve enviar o erro sem o consentimento', () async {
    report(StateError('falha'), StackTrace.current);
    await pumpEventQueue();

    expect(repository.recorded, isEmpty);
  });

  test('deve enviar o erro com o consentimento ligado', () async {
    repository.isEnabled = true;

    report(StateError('falha'), StackTrace.current);
    await pumpEventQueue();

    expect(repository.recorded.single.message, 'Bad state: falha');
  });

  test('deve mascarar segredos na mensagem enviada', () async {
    repository.isEnabled = true;

    report(Exception('GET /movie?api_key=abc123'), null);
    await pumpEventQueue();

    expect(repository.recorded.single.message, contains('api_key=***'));
  });

  test('deve mascarar segredos na stack enviada', () async {
    repository.isEnabled = true;
    final stack = StackTrace.fromString('#0 main (file.dart?api_key=abc123)');

    report(StateError('falha'), stack);
    await pumpEventQueue();

    expect(repository.recorded.single.stack, contains('api_key=***'));
  });

  test('deve enviar a stack vazia quando o erro vier sem stack', () async {
    repository.isEnabled = true;

    report(StateError('falha'), null);
    await pumpEventQueue();

    expect(repository.recorded.single.stack, isEmpty);
  });

  test('não deve propagar a falha do próprio serviço de relatórios', () async {
    repository
      ..isEnabled = true
      ..failure = StateError('crashlytics fora do ar');

    report(StateError('falha'), null);

    await expectLater(pumpEventQueue(), completes);
  });

  test('não deve propagar a falha síncrona do serviço de relatórios', () {
    final report = ReportUnhandledError(
      _SyncThrowingRepository(),
      redact: (text) => text,
    );

    expect(() => report(StateError('falha'), null), returnsNormally);
  });
}

/// Lança antes de devolver o Future, como um repositório sem `async`.
final class _SyncThrowingRepository extends FakeCrashReportingRepository {
  _SyncThrowingRepository() : super(isEnabled: true);

  @override
  Future<void> record(CrashReport report) =>
      throw StateError('crashlytics fora do ar');
}
