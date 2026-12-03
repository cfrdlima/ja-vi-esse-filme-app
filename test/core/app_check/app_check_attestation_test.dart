import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/app_check/app_check_attestation.dart';
import 'package:ja_vi_esse_filme/core/config/app_config.dart';

void main() {
  const token = '123a4567-b89c-12d3-e456-789012345678';

  test('deve usar o Play Integrity no release sem token', () {
    final attestation = chooseAttestation(
      debugToken: '',
      buildMode: BuildMode.release,
    );

    expect(attestation, isA<PlayIntegrityAttestation>());
  });

  test('deve usar o provedor de debug com o token no desenvolvimento', () {
    final attestation = chooseAttestation(
      debugToken: token,
      buildMode: BuildMode.development,
    );

    expect((attestation as DebugAttestation).token, token);
  });

  test('deve deixar o SDK gerar o token no desenvolvimento sem token', () {
    final attestation = chooseAttestation(
      debugToken: '',
      buildMode: BuildMode.development,
    );

    expect((attestation as DebugAttestation).token, isNull);
  });

  test('deve tirar espaços e quebras de linha do token', () {
    final attestation = chooseAttestation(
      debugToken: ' $token\n',
      buildMode: BuildMode.development,
    );

    expect((attestation as DebugAttestation).token, token);
  });

  test('deve recusar o token de debug num build release', () {
    expect(
      () => chooseAttestation(debugToken: token, buildMode: BuildMode.release),
      throwsA(isA<ConfigException>()),
    );
  });

  test('deve recusar token de debug que não é um UUID', () {
    expect(
      () => chooseAttestation(
        debugToken: 'nao-e-uuid',
        buildMode: BuildMode.development,
      ),
      throwsA(isA<ConfigException>()),
    );
  });

  test('não deve pôr o token na mensagem de erro', () {
    final error = _configErrorOf(
      () => chooseAttestation(debugToken: token, buildMode: BuildMode.release),
    );

    expect(error.toString(), isNot(contains(token)));
  });

  test('não deve pôr o token malformado na mensagem de erro', () {
    const malformed = 'segredo-quase-uuid';
    final error = _configErrorOf(
      () => chooseAttestation(
        debugToken: malformed,
        buildMode: BuildMode.development,
      ),
    );

    expect(error.toString(), isNot(contains(malformed)));
  });

  test('não deve pôr o token no toString do provedor de debug', () {
    const attestation = DebugAttestation(token: token);

    expect(attestation.toString(), isNot(contains(token)));
  });
}

ConfigException _configErrorOf(void Function() action) {
  try {
    action();
  } on ConfigException catch (error) {
    return error;
  }
  fail('deveria lançar ConfigException');
}
