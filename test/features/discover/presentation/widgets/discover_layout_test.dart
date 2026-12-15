import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/discover/presentation/widgets/discover_layout.dart';

import '../../../../helpers/test_app.dart';

/// Como a fonte grande do Android 14: dobra o texto comum e quase não mexe nos
/// tamanhos grandes.
class _AndroidLargeFont extends TextScaler {
  const _AndroidLargeFont();

  @override
  double scale(double fontSize) =>
      fontSize <= 20 ? fontSize * 2 : fontSize + 20;

  @override
  double get textScaleFactor => 2;
}

void main() {
  Future<bool> scrollsHeader(
    WidgetTester tester, {
    required double height,
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    late bool scrolls;
    await tester.pumpWidget(
      testApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: textScaler),
          child: Align(
            child: SizedBox(
              height: height,
              child: DiscoverLayout(
                header: const Text('cabeçalho'),
                gridBuilder: (scrollingHeader) {
                  scrolls = scrollingHeader != null;
                  return scrollingHeader ?? const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      ),
    );
    return scrolls;
  }

  testWidgets('deve prender o cabeçalho num celular pequeno em pé', (
    tester,
  ) async {
    expect(await scrollsHeader(tester, height: 456), isFalse);
  });

  testWidgets('deve rolar o cabeçalho num celular deitado', (tester) async {
    expect(await scrollsHeader(tester, height: 240), isTrue);
  });

  testWidgets('deve rolar o cabeçalho num celular pequeno com a fonte 2x', (
    tester,
  ) async {
    expect(
      await scrollsHeader(
        tester,
        height: 456,
        textScaler: const _AndroidLargeFont(),
      ),
      isTrue,
    );
  });

  testWidgets('deve prender o cabeçalho num celular comum com a fonte 2x', (
    tester,
  ) async {
    expect(
      await scrollsHeader(
        tester,
        height: 700,
        textScaler: const _AndroidLargeFont(),
      ),
      isFalse,
    );
  });
}
