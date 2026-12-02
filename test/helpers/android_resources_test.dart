import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'android_resources.dart';

void main() {
  test('deve escrever a cor como #RRGGBB, sem o alfa', () {
    expect(androidHex(const Color(0xFF0F0F23)), '#0F0F23');
  });

  test('deve manter os zeros à esquerda', () {
    expect(androidHex(const Color(0xFF00000A)), '#00000A');
  });

  test('deve ler o XML sem os comentários', () {
    expect(readAndroidResource('values/colors.xml'), isNot(contains('<!--')));
  });
}
