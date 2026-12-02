import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/data/repositories/unavailable_crash_reporting_repository.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/domain/entities/crash_report.dart';

void main() {
  const repository = UnavailableCrashReportingRepository();

  test('deve ficar desligado sem o Firebase', () {
    expect(repository.isEnabled, isFalse);
  });

  test('deve falhar ao ligar sem o Firebase', () {
    expect(repository.enable(), throwsA(isA<UnexpectedFailure>()));
  });

  test('deve desligar sem erro sem o Firebase', () {
    expect(repository.disable(), completes);
  });

  test('deve ignorar o relatório sem o Firebase', () {
    expect(
      repository.record(const CrashReport(message: 'erro', stack: '')),
      completes,
    );
  });
}
