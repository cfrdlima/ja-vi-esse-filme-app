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

  // O Gradle só confere se o key.properties existe: uma chave errada passaria.
  test('o README deve mandar conferir o certificado do APK de release', () {
    final readme = File('README.md').readAsStringSync();

    expect(
      readme,
      allOf(
        contains('apksigner verify --print-certs'),
        contains(
          '3bc1b9b36ab285ec36f3b31da6129eab49ad2934d2c85a41918bc9b162d82a66',
        ),
      ),
    );
  });

  for (final path in ['CLAUDE.md', 'README.md']) {
    group('comando de build release do $path', () {
      late String command;

      setUpAll(() {
        command = buildApkCommand(File(path).readAsStringSync());
      });

      test('deve ofuscar o código Dart', () {
        expect(command, contains('--obfuscate'));
      });

      test('deve separar os símbolos em build/symbols', () {
        expect(command, contains('--split-debug-info=build/symbols'));
      });

      test('deve pôr aspas na substituição do APP_VERSION', () {
        expect(command, contains(r'--dart-define=APP_VERSION="$('));
      });
    });
  }
}

/// Junta as linhas do primeiro `flutter build apk`, seguindo as quebras com
/// `\` do shell. Devolve vazio quando o documento não traz o comando.
String buildApkCommand(String markdown) {
  final lines = markdown.split(RegExp(r'\r?\n'));
  final start = lines.indexWhere(
    (line) => line.startsWith('flutter build apk'),
  );
  if (start < 0) return '';
  final command = <String>[];
  for (final line in lines.skip(start)) {
    command.add(line);
    if (!line.trimRight().endsWith(r'\')) break;
  }
  return command.join('\n');
}
