import 'package:firebase_app_check/firebase_app_check.dart';

import '../bootstrap/app_bootstrap.dart';
import 'app_check_attestation.dart';

/// Traduz o provedor escolhido (decisão 023) para o do SDK no Android.
AndroidAppCheckProvider androidProviderFor(AppCheckAttestation attestation) =>
    switch (attestation) {
      PlayIntegrityAttestation() => const AndroidPlayIntegrityProvider(),
      DebugAttestation(:final token) => AndroidDebugProvider(debugToken: token),
    };

/// O App Check precisa estar ativo antes do primeiro uso do Auth ou do
/// Firestore, senão essas chamadas saem sem token e o enforcement as recusa.
/// Uma falha sobe para o `bootstrapApp`, que reporta e sobe o app.
Future<void> initializeWithAppCheck({
  required AppInitializer initializeFirebase,
  required AppInitializer activateAppCheck,
}) async {
  await initializeFirebase();
  await activateAppCheck();
}
