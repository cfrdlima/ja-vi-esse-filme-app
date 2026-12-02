import '../entities/crash_report.dart';

/// Envio de relatórios de erro, só com o consentimento do usuário
/// (decisão 022). O consentimento começa desligado.
abstract interface class CrashReportingRepository {
  bool get isEnabled;

  /// Liga o envio sem mandar nada guardado antes do consentimento.
  Future<void> enable();

  /// Desliga o envio e descarta o que ainda não saiu do aparelho.
  Future<void> disable();

  Future<void> record(CrashReport report);
}
