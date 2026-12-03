import '../../../../core/error/failures.dart';
import '../../domain/entities/crash_report.dart';
import '../../domain/repositories/crash_reporting_repository.dart';

/// Os relatórios quando o Firebase não subiu: o envio fica desligado e ligar
/// mostra o erro, em vez de derrubar o app.
final class UnavailableCrashReportingRepository
    implements CrashReportingRepository {
  const UnavailableCrashReportingRepository();

  @override
  bool get isEnabled => false;

  @override
  Future<void> enable() async =>
      throw const UnexpectedFailure('crashlytics: firebase indisponível');

  /// Sem Firebase não há nada para desligar.
  @override
  Future<void> disable() async {}

  @override
  Future<void> record(CrashReport report) async {}
}
