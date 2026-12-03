// Guarda contra regressão da política de privacidade, que é texto e não tem
// código Dart para testar. A cópia publicada no Pages sai deste arquivo
// (decisão 006), então o que for barrado aqui não chega ao público.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String policy;

  setUpAll(() {
    policy = File('docs/PRIVACIDADE.md').readAsStringSync();
  });

  test('não deve ter marcador A REVISAR', () {
    expect(policy, isNot(contains('A REVISAR')));
  });

  test('deve declarar a vigência com data explícita', () {
    expect(
      policy,
      matches(
        RegExp(
          r'\*\*Vigência:\*\* a partir de \d{1,2} de '
          r'(janeiro|fevereiro|março|abril|maio|junho|julho|agosto|setembro|'
          r'outubro|novembro|dezembro) de \d{4}',
        ),
      ),
    );
  });

  test(
    'deve citar a versão do flutter_cache_manager que está no pubspec.lock',
    () {
      final lock = File('pubspec.lock').readAsStringSync();
      final lockedVersion = RegExp(
        r'flutter_cache_manager:\n(?:\s+.*\n)*?\s+version: "([^"]+)"',
      ).firstMatch(lock)![1]!;

      expect(policy, contains('flutter_cache_manager $lockedVersion'));
    },
  );
}
