// Guarda o splash do app (decisão 021), que é recurso do Android sem código
// Dart. Os XML são lidos como texto, como no `manifest_test.dart`.
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/theme/app_colors.dart';

import '../helpers/android_resources.dart';

String _style(String xml, String name) => RegExp(
  '<style\\s+name="$name"[^>]*>(.*?)</style>',
  dotAll: true,
).firstMatch(xml)![1]!;

Matcher _item(String name, String value) =>
    matches(RegExp('<item\\s+name="$name">$value</item>'));

void main() {
  test('deve ter o fundo claro do splash', () {
    expect(
      readAndroidResource('values/colors.xml'),
      contains('<color name="splash_background">#F1F1F4</color>'),
    );
  });

  test('deve ter o fundo do app atrás do primeiro quadro', () {
    expect(
      readAndroidResource('values/colors.xml'),
      contains(
        '<color name="app_background">${androidHex(AppColors.background)}</color>',
      ),
    );
  });

  // Até o Android 11, o splash é o fundo da janela do LaunchTheme.
  for (final folder in ['drawable', 'drawable-v21']) {
    group('launch_background em $folder', () {
      late String xml;

      setUp(() => xml = readAndroidResource('$folder/launch_background.xml'));

      test('deve pintar o fundo claro', () {
        expect(
          xml,
          matches(
            RegExp(r'<item\s+android:drawable="@color/splash_background"'),
          ),
        );
      });

      test('deve centralizar o sofá', () {
        final sofa = RegExp(
          r'<item\b[^>]*android:drawable="@drawable/ic_launcher_foreground"[^>]*>',
        ).firstMatch(xml)?[0];

        expect(sofa, contains('android:gravity="center"'));
      });
    });
  }

  // O modo noturno pesa mais que a versão da API na escolha do recurso, então
  // cada pasta precisa do seu LaunchTheme.
  for (final folder in ['values-v31', 'values-night-v31']) {
    group('splash do Android 12 em $folder', () {
      late String launchTheme;

      setUp(
        () => launchTheme = _style(
          readAndroidResource('$folder/styles.xml'),
          'LaunchTheme',
        ),
      );

      test('deve usar o fundo claro', () {
        expect(
          launchTheme,
          _item(
            'android:windowSplashScreenBackground',
            '@color/splash_background',
          ),
        );
      });

      test('deve mostrar o sofá', () {
        expect(
          launchTheme,
          _item(
            'android:windowSplashScreenAnimatedIcon',
            '@drawable/ic_launcher_foreground',
          ),
        );
      });
    });
  }

  for (final folder in ['values', 'values-night']) {
    test('deve pôr o fundo do app atrás do Flutter em $folder', () {
      final normalTheme = _style(
        readAndroidResource('$folder/styles.xml'),
        'NormalTheme',
      );

      expect(
        normalTheme,
        _item('android:windowBackground', '@color/app_background'),
      );
    });
  }
}
