import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/photo_strip.dart';
import 'package:ja_vi_esse_filme/core/details/photo_viewer_screen.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  final photos = [for (var i = 1; i <= 10; i++) '/$i.jpg'];

  Future<void> pumpStrip(WidgetTester tester) => tester.pumpWidget(
    testApp(
      home: Scaffold(body: PhotoStrip(photos: photos)),
    ),
  );

  Future<void> openSecond(WidgetTester tester) async {
    await pumpStrip(tester);
    await tester.tap(find.bySemanticsLabel(l10n.photoOf(2, 10)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('só deve baixar as fotos perto da vista', (tester) async {
    useNarrowPhone(tester);
    await pumpStrip(tester);

    expect(
      find.byType(CachedNetworkImage).evaluate().length,
      lessThan(photos.length),
    );
  });

  testWidgets('o toque deve abrir a foto tocada em tela cheia', (tester) async {
    await openSecond(tester);

    expect(
      find.descendant(
        of: find.byType(PhotoViewerScreen),
        matching: find.text(l10n.photoOf(2, 10)),
      ),
      findsOneWidget,
    );
  });

  testWidgets('os botões devem passar as fotos e parar nas pontas', (
    tester,
  ) async {
    await openSecond(tester);

    await tester.tap(find.byTooltip(l10n.photoPrevious));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      [
        find.text(l10n.photoOf(1, 10)).evaluate().length,
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.chevron_left),
            )
            .onPressed,
      ],
      [1, null],
    );
  });

  testWidgets('arrastar deve passar para a próxima', (tester) async {
    await openSecond(tester);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(l10n.photoOf(3, 10)), findsOneWidget);
  });

  testWidgets('fechar deve voltar aos detalhes', (tester) async {
    await openSecond(tester);

    await tester.tap(find.byType(CloseButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(PhotoViewerScreen), findsNothing);
  });

  testWidgets('a tela cheia deve ser acessível com a fonte 2x em 320dp', (
    tester,
  ) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpStrip(tester);
    await tester.tap(find.bySemanticsLabel(l10n.photoOf(1, 10)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await expectAccessible(tester);
  });

  testWidgets('o leitor de tela deve conseguir abrir a foto', (tester) async {
    await pumpStrip(tester);

    tester.semantics.tap(find.semantics.byLabel(l10n.photoOf(1, 10)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(PhotoViewerScreen), findsOneWidget);
  });

  testWidgets('o leitor de tela deve ouvir a troca de foto', (tester) async {
    await openSecond(tester);

    expect(
      tester.getSemantics(find.text(l10n.photoOf(2, 10))),
      isSemantics(isLiveRegion: true),
    );
  });

  testWidgets('na última foto, não deve haver próxima', (tester) async {
    await tester.pumpWidget(
      testApp(home: PhotoViewerScreen(photos: photos, initialIndex: 9)),
    );

    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.chevron_right),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('a faixa deve ser acessível com a fonte 2x em 320dp', (
    tester,
  ) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: PhotoStrip(photos: photos),
          ),
        ),
      ),
    );

    await expectAccessible(tester);
  });
}
