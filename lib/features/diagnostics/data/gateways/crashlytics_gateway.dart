/// Fachada fina sobre o `FirebaseCrashlytics`, para o repositório ser testado
/// com fakes. Repassa as exceções do SDK sem traduzir.
abstract interface class CrashlyticsGateway {
  /// A escolha gravada pelo SDK, que vale entre aberturas do app.
  bool get isCollectionEnabled;

  Future<void> setCollectionEnabled(bool enabled);

  Future<void> deleteUnsentReports();

  Future<void> recordFatal({required String message, required String stack});
}
