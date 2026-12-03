import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/app_check/app_check_activation.dart';
import 'package:ja_vi_esse_filme/core/app_check/app_check_attestation.dart';
import 'package:ja_vi_esse_filme/core/bootstrap/app_bootstrap.dart';

void main() {
  group('androidProviderFor', () {
    test('deve mapear o Play Integrity para o provedor do SDK', () {
      final provider = androidProviderFor(const PlayIntegrityAttestation());

      expect(provider, isA<AndroidPlayIntegrityProvider>());
    });

    test('deve passar o token de debug ao provedor do SDK', () {
      const token = '123a4567-b89c-12d3-e456-789012345678';

      final provider = androidProviderFor(const DebugAttestation(token: token));

      expect((provider as AndroidDebugProvider).debugToken, token);
    });

    test('deve deixar o SDK gerar o token quando não há um', () {
      final provider = androidProviderFor(const DebugAttestation());

      expect((provider as AndroidDebugProvider).debugToken, isNull);
    });
  });

  group('initializeWithAppCheck', () {
    late List<String> calls;

    setUp(() {
      calls = [];
    });

    test('deve ativar o App Check depois de inicializar o Firebase', () async {
      await initializeWithAppCheck(
        initializeFirebase: () async => calls.add('firebase'),
        activateAppCheck: () async => calls.add('appCheck'),
      );

      expect(calls, ['firebase', 'appCheck']);
    });

    test('não deve ativar o App Check se o Firebase não subir', () async {
      await expectLater(
        initializeWithAppCheck(
          initializeFirebase: () async => throw StateError('sem Firebase'),
          activateAppCheck: () async => calls.add('appCheck'),
        ),
        throwsStateError,
      );

      expect(calls, isEmpty);
    });

    test('deve reportar a falha do App Check e subir o app', () async {
      final failure = StateError('App Check indisponível');
      final reported = <Object>[];

      await bootstrapApp(
        initialize: () => initializeWithAppCheck(
          initializeFirebase: () async {},
          activateAppCheck: () async => throw failure,
        ),
        run: () => calls.add('run'),
        report: (error, _) => reported.add(error),
      );

      expect([...reported, ...calls], [failure, 'run']);
    });
  });
}
