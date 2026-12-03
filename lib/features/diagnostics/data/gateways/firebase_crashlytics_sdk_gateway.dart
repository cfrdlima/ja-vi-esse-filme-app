import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'crashlytics_gateway.dart';

/// Sem lógica: só repassa ao SDK (testado no emulador, não em unidade).
final class FirebaseCrashlyticsSdkGateway implements CrashlyticsGateway {
  FirebaseCrashlyticsSdkGateway(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  bool get isCollectionEnabled => _crashlytics.isCrashlyticsCollectionEnabled;

  @override
  Future<void> setCollectionEnabled(bool enabled) =>
      _crashlytics.setCrashlyticsCollectionEnabled(enabled);

  @override
  Future<void> deleteUnsentReports() => _crashlytics.deleteUnsentReports();

  // A mensagem já mascarada vai no lugar da exceção, e a stack é refeita do
  // texto mascarado (decisão 022).
  @override
  Future<void> recordFatal({required String message, required String stack}) =>
      _crashlytics.recordError(
        message,
        StackTrace.fromString(stack),
        fatal: true,
      );
}
