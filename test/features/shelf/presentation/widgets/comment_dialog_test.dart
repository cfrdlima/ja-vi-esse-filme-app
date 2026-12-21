import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/comment.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/widgets/comment_dialog.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);

  /// Abre o diálogo e devolve onde a resposta vai cair.
  Future<List<CommentAnswer?>> open(
    WidgetTester tester, {
    Comment? initial,
  }) async {
    final answers = <CommentAnswer?>[];
    await tester.pumpWidget(
      testApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answers.add(
              await CommentDialog.show(context, initial: initial),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return answers;
  }

  Finder action(String label) => find.widgetWithText(TextButton, label);

  bool isEnabled(WidgetTester tester, String label) =>
      tester.widget<TextButton>(action(label)).onPressed != null;

  testWidgets('vazio, deve ter o contador zerado, sem erro, e não salvar', (
    tester,
  ) async {
    await open(tester);

    expect(find.text(l10n.commentCounter(0, 200)), findsOneWidget);
    expect(find.text(l10n.commentHelp), findsOneWidget);
    expect(isEnabled(tester, l10n.commentSave), isFalse);
  });

  testWidgets('sem comentário, não deve oferecer apagar', (tester) async {
    await open(tester);

    expect(find.text(l10n.commentDelete), findsNothing);
  });

  testWidgets('deve abrir com o comentário atual', (tester) async {
    await open(tester, initial: Comment('Bom'));

    expect(find.widgetWithText(TextField, 'Bom'), findsOneWidget);
    expect(find.text(l10n.commentEdit), findsOneWidget);
  });

  testWidgets('deve devolver o texto ao salvar', (tester) async {
    final answers = await open(tester);

    await tester.enterText(find.byType(TextField), ' Muito bom ');
    await tester.pump();
    await tester.tap(action(l10n.commentSave));
    await tester.pumpAndSettle();

    expect(answers, [(comment: Comment('Muito bom'))]);
  });

  testWidgets('o Enter do teclado deve salvar', (tester) async {
    final answers = await open(tester);

    await tester.enterText(find.byType(TextField), 'Bom');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(answers, [(comment: Comment('Bom'))]);
  });

  testWidgets('apagar deve responder sem comentário', (tester) async {
    final answers = await open(tester, initial: Comment('Bom'));

    await tester.tap(action(l10n.commentDelete));
    await tester.pumpAndSettle();

    expect(answers, [(comment: null)]);
  });

  testWidgets('longo demais, deve dizer o limite e não salvar', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField), 'a' * 201);
    await tester.pump();

    expect(find.text(l10n.commentTooLong(200)), findsOneWidget);
    expect(isEnabled(tester, l10n.commentSave), isFalse);
  });

  testWidgets('o contador deve contar o emoji como dois', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField), '😀');
    await tester.pump();

    expect(find.text(l10n.commentCounter(2, 200)), findsOneWidget);
  });

  // Um toque sem querer jogaria fora o que a pessoa escreveu.
  testWidgets('o toque fora não deve fechar', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Quase pronto');

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text('Quase pronto'), findsOneWidget);
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await open(tester, initial: Comment('Muito bom, vale a pena. ' * 8));

    await expectAccessible(tester);
  });
}
