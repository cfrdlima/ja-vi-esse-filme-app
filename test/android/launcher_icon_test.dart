// Guarda o ícone do app (decisão 021), que é recurso do Android sem código
// Dart. Os XML são lidos como texto, como no `manifest_test.dart`.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/theme/app_colors.dart';

import '../helpers/android_resources.dart';

void main() {
  group('ícone adaptativo', () {
    test('deve usar o sofá vetorial como frente', () {
      final xml = readAndroidResource('mipmap-anydpi-v26/ic_launcher.xml');

      expect(
        xml,
        matches(
          RegExp(
            r'<foreground\s+android:drawable="@drawable/ic_launcher_foreground"',
          ),
        ),
      );
    });

    test('deve usar a cor de fundo do ícone', () {
      final xml = readAndroidResource('mipmap-anydpi-v26/ic_launcher.xml');

      expect(
        xml,
        matches(
          RegExp(
            r'<background\s+android:drawable="@color/ic_launcher_background"',
          ),
        ),
      );
    });

    test('deve ter o fundo claro da versão web', () {
      final xml = readAndroidResource('values/colors.xml');

      expect(
        xml,
        contains('<color name="ic_launcher_background">#F1F1F4</color>'),
      );
    });

    test('deve desenhar a frente no canvas de 108 do ícone adaptativo', () {
      final xml = readAndroidResource('drawable/ic_launcher_foreground.xml');

      expect(
        xml,
        allOf(
          contains('android:viewportWidth="108"'),
          contains('android:viewportHeight="108"'),
        ),
      );
    });

    // O vetor repete as cores do tema, que o Android não lê do Dart.
    group('cores do sofá', () {
      Iterable<String> colors(String attribute) =>
          RegExp('android:$attribute="(#[0-9A-F]{6})"')
              .allMatches(
                readAndroidResource('drawable/ic_launcher_foreground.xml'),
              )
              .map((match) => match[1]!);

      test('deve pintar o sofá com o dourado do tema', () {
        expect(colors('fillColor'), contains(androidHex(AppColors.gold)));
      });

      test('deve usar só o dourado e o fundo do tema no preenchimento', () {
        expect(colors('fillColor').toSet(), {
          androidHex(AppColors.gold),
          androidHex(AppColors.background),
        });
      });

      test('deve contornar o sofá com o fundo do tema', () {
        expect(colors('strokeColor').toSet(), {
          androidHex(AppColors.background),
        });
      });
    });
  });

  // A API 24 e 25 não conhecem o ícone adaptativo e usam os PNGs.
  group('ícone legado', () {
    const sizes = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };

    Future<ui.Image> decode(WidgetTester tester, String density) async {
      final bytes = File(
        'android/app/src/main/res/mipmap-$density/ic_launcher.png',
      ).readAsBytesSync();
      final image = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(bytes);
        return (await codec.getNextFrame()).image;
      });
      addTearDown(image!.dispose);
      return image;
    }

    for (final MapEntry(key: density, value: size) in sizes.entries) {
      testWidgets('deve ter $size px em $density', (tester) async {
        final image = await decode(tester, density);

        expect((image.width, image.height), (size, size));
      });

      // O Android 7 não recorta o ícone legado: o canto arredondado vem do PNG.
      testWidgets('deve ter o canto transparente em $density', (tester) async {
        final image = await decode(tester, density);
        final pixels = (await tester.runAsync(image.toByteData))!;

        expect(pixels.getUint8(3), 0);
      });

      // Acima do encosto do sofá só há fundo, e o ícone do template do
      // Flutter é transparente ali.
      testWidgets('deve ter o fundo claro acima do sofá em $density', (
        tester,
      ) async {
        final image = await decode(tester, density);
        final pixels = (await tester.runAsync(image.toByteData))!;
        final offset = ((size * 0.12).floor() * size + size ~/ 2) * 4;

        expect(pixels.buffer.asUint8List(offset, 4), [0xF1, 0xF1, 0xF4, 0xFF]);
      });
    }
  });
}
