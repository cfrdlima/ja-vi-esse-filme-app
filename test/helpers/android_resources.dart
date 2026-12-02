import 'dart:io';
import 'dart:ui';

/// Lê um XML de `android/app/src/main/res` sem os comentários, para que um
/// atributo comentado não conte como presente.
String readAndroidResource(String path) => File(
  'android/app/src/main/res/$path',
).readAsStringSync().replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

/// A cor no formato `#RRGGBB` dos recursos do Android.
String androidHex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
