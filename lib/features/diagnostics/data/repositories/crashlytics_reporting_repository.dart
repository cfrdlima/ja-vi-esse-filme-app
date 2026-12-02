import '../../../../core/error/failures.dart';
import '../../domain/entities/crash_report.dart';
import '../../domain/repositories/crash_reporting_repository.dart';
import '../gateways/crashlytics_gateway.dart';

/// O consentimento fica gravado só no SDK (decisão 022). O valor em memória
/// existe porque o SDK só aplica o "desligar" na próxima abertura.
final class CrashlyticsReportingRepository implements CrashReportingRepository {
  CrashlyticsReportingRepository(this._gateway)
    : _enabled = _gateway.isCollectionEnabled;

  final CrashlyticsGateway _gateway;
  bool _enabled;

  @override
  bool get isEnabled => _enabled;

  /// Com a coleta desligada, o SDK guarda as falhas no aparelho e as envia
  /// quando ela é ligada. O descarte vem antes, para nada de antes do
  /// consentimento sair.
  @override
  Future<void> enable() async {
    try {
      await _gateway.deleteUnsentReports();
      await _gateway.setCollectionEnabled(true);
    } on Object {
      throw const UnexpectedFailure('crashlytics: falha ao ligar');
    }
    _enabled = true;
  }

  /// Para de enviar na hora, mesmo que o SDK falhe ao gravar a escolha. Só
  /// a gravação conta como falha: com a coleta desligada, o que sobrou no
  /// aparelho não sai, e ligar de novo o descarta antes.
  @override
  Future<void> disable() async {
    _enabled = false;
    try {
      await _gateway.setCollectionEnabled(false);
    } on Object {
      throw const UnexpectedFailure('crashlytics: falha ao desligar');
    }
    try {
      await _gateway.deleteUnsentReports();
    } on Object {
      // Ver acima: o envio já está desligado.
    }
  }

  /// Todo erro que chega aqui escapou do app, por isso vai como fatal (que o
  /// Flutter envia na hora, sem esperar a próxima abertura).
  @override
  Future<void> record(CrashReport report) =>
      _gateway.recordFatal(message: report.message, stack: report.stack);
}
