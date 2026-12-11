// Guarda contra regressão do build release, que é configuração do Gradle e
// comando de shell, sem código Dart para testar (decisão 024).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String appGradle;

  setUpAll(() {
    appGradle = File('android/app/build.gradle.kts').readAsStringSync();
  });

  test('o release não deve ser assinado com a chave de debug', () {
    expect(appGradle, isNot(contains('signingConfigs.getByName("debug")')));
  });

  test('o release deve ser assinado com a configuração de release', () {
    expect(appGradle, contains('signingConfigs.getByName("release")'));
  });

  test('o build release deve falhar quando faltar o key.properties', () {
    expect(appGradle, contains('throw GradleException'));
  });
}
