import '../config/app_config.dart';

/// Como o build foi compilado. Só o release usa o Play Integrity.
enum BuildMode { release, development }

/// Provedor de atestado do App Check (decisão 023), sem depender do SDK.
sealed class AppCheckAttestation {
  const AppCheckAttestation();
}

final class PlayIntegrityAttestation extends AppCheckAttestation {
  const PlayIntegrityAttestation();
}

/// Sem [token], o SDK gera um e o mostra no logcat para cadastro no console.
final class DebugAttestation extends AppCheckAttestation {
  const DebugAttestation({this.token});

  /// Libera o backend a partir de qualquer aparelho: nunca vai para log.
  final String? token;

  @override
  String toString() =>
      'DebugAttestation(token: ${token == null ? '-' : '***'})';
}

// O console do Firebase só aceita token de debug no formato UUID.
final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// Escolhe o provedor a partir do `APP_CHECK_DEBUG_TOKEN` (decisão 023).
///
/// Um release com token lança [ConfigException]: um `env/prod.json` copiado
/// do dev não pode levar o token para produção. A mensagem nunca traz o token.
AppCheckAttestation chooseAttestation({
  required String debugToken,
  required BuildMode buildMode,
}) {
  final token = debugToken.trim();
  if (buildMode == BuildMode.release) {
    if (token.isNotEmpty) {
      throw const ConfigException(
        'APP_CHECK_DEBUG_TOKEN não pode ir para um build release',
      );
    }
    return const PlayIntegrityAttestation();
  }
  if (token.isEmpty) return const DebugAttestation();
  if (!_uuid.hasMatch(token)) {
    throw const ConfigException('APP_CHECK_DEBUG_TOKEN precisa ser um UUID');
  }
  return DebugAttestation(token: token);
}
