/// O switch "Enviar relatórios de erro" no Perfil (decisão 022).
sealed class CrashReportingConsentState {
  const CrashReportingConsentState({required this.enabled});

  /// O que vale agora para o envio.
  final bool enabled;
}

final class ConsentReady extends CrashReportingConsentState {
  const ConsentReady({required super.enabled});
}

/// Gravando a escolha; o switch já mostra o valor pedido.
final class ConsentSaving extends CrashReportingConsentState {
  const ConsentSaving({required super.enabled});
}

/// A escolha não foi gravada. [requested] é o que o "tentar de novo" repete.
final class ConsentSaveFailed extends CrashReportingConsentState {
  const ConsentSaveFailed({required super.enabled, required this.requested});

  final bool requested;
}
