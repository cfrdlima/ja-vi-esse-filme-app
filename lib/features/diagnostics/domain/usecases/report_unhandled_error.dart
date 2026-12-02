import 'dart:async';

import '../../../../core/error/secret_redactor.dart';
import '../entities/crash_report.dart';
import '../repositories/crash_reporting_repository.dart';

/// Manda um erro não tratado ao serviço de relatórios, só com o
/// consentimento ligado naquele momento (decisão 022). O SDK só aplica o
/// "desligar" na próxima abertura, e esta checagem para o envio na hora.
class ReportUnhandledError {
  ReportUnhandledError(this._repository);

  final CrashReportingRepository _repository;

  void call(Object error, StackTrace? stack) {
    if (!_repository.isEnabled) return;
    final report = CrashReport(
      message: redactSecrets(error.toString()),
      stack: redactSecrets(stack?.toString() ?? ''),
    );
    // Uma falha ao enviar não pode voltar ao reporter global: viraria um
    // erro não tratado, que tentaria enviar de novo.
    unawaited(_repository.record(report).catchError((Object _) {}));
  }
}
