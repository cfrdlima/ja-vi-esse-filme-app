/// Um erro não tratado pronto para sair do aparelho: só texto, já mascarado,
/// nunca a exceção original (o `toString` dela pode levar URI, token ou
/// e-mail, decisão 022).
final class CrashReport {
  const CrashReport({required this.message, required this.stack});

  final String message;
  final String stack;
}
