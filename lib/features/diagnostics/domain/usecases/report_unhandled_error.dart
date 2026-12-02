import 'dart:async';

import '../entities/crash_report.dart';
import '../repositories/crash_reporting_repository.dart';

/// Manda um erro não tratado ao serviço de relatórios, só com o
/// consentimento ligado naquele momento (decisão 022). O SDK só aplica o
/// "desligar" na próxima abertura, e esta checagem para o envio na hora.
///
/// [redact] mascara credenciais e e-mail no texto que sai do aparelho; o
/// `main.dart` passa o `redactSecrets`, que fica fora do domínio.
class ReportUnhandledError {
  ReportUnhandledError(this._repository, {required this.redact});

  final CrashReportingRepository _repository;
  final String Function(String text) redact;

  void call(Object error, StackTrace? stack) {
    if (!_repository.isEnabled) return;
    final report = CrashReport(
      message: redact(error.toString()),
      stack: redact(stack?.toString() ?? ''),
    );
    // Uma falha ao enviar não pode voltar ao reporter global: viraria um
    // erro não tratado, que tentaria enviar de novo.
    // `Future.sync` pega também o erro lançado antes do Future existir.
    unawaited(
      Future.sync(() => _repository.record(report)).catchError((Object _) {}),
    );
  }
}
