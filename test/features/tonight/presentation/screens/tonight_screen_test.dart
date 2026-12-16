import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';
import 'package:ja_vi_esse_filme/core/widgets/poster_skeleton.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_genre.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/formatting/movie_genre_label.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/my_streamings_notifier.dart';
import 'package:ja_vi_esse_filme/features/tonight/domain/entities/suggestion.dart';
import 'package:ja_vi_esse_filme/features/tonight/presentation/screens/tonight_screen.dart';
import 'package:ja_vi_esse_filme/features/tonight/presentation/state/tonight_notifier.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_my_streamings_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late Completer<PagedResult<Suggestion>> response;
  late List<TitleFilter> filters;
  late List<Suggestion> opened;

  setUp(() {
    filters = [];
    opened = [];
  });

  Future<void> pumpScreen(WidgetTester tester, {bool withRuntime = true}) =>
      tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => MyStreamingsNotifier(
                repository: FakeMyStreamingsRepository(),
              ),
            ),
            ChangeNotifierProvider(
              create: (_) {
                final notifier = TonightNotifier<MovieGenre>(
                  explore: (_, filter, {required page}) {
                    filters.add(filter);
                    return (response = Completer()).future;
                  },
                  wasSeen: (_) async => false,
                  fits: (_, _) async => true,
                  random: Random(1),
                );
                unawaited(notifier.draw());
                return notifier;
              },
            ),
          ],
          child: testApp(
            home: TonightScreen<MovieGenre>(
              genres: MovieGenre.values,
              genreLabelOf: (genre) => movieGenreLabel(l10n, genre),
              withRuntime: withRuntime,
              untitledLabel: l10n.movieUntitled,
              placeholderIcon: Icons.movie_outlined,
              onOpen: opened.add,
              onChooseStreamings: () async {},
            ),
          ),
        ),
      );

  Future<void> answer(WidgetTester tester, [List<Suggestion>? items]) async {
    response.complete(
      PagedResult(
        items:
            items ??
            [
              Suggestion(
                id: 7,
                title: 'O Auto da Compadecida de Nome Bem Comprido',
                date: DateTime(2000, 9, 15),
                voteAverage: 8.4,
              ),
            ],
        page: 1,
        totalPages: items == null ? 1 : 0,
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('deve sortear ao abrir, com o skeleton', (tester) async {
    await pumpScreen(tester);

    expect([find.byType(PosterSkeleton), filters.length], [findsOneWidget, 1]);
  });

  testWidgets('deve mostrar o título sorteado, o ano e a nota', (tester) async {
    await pumpScreen(tester);
    await answer(tester);

    expect([
      find.text('O Auto da Compadecida de Nome Bem Comprido'),
      find.text('2000'),
      find.text('8,4'),
    ], everyElement(findsOneWidget));
  });

  testWidgets('"Ver detalhes" deve abrir o sorteado', (tester) async {
    await pumpScreen(tester);
    await answer(tester);

    await tester.tap(find.text(l10n.tonightOpen));

    expect(opened.single.id, 7);
  });

  testWidgets('"Sortear outro" deve sortear de novo', (tester) async {
    await pumpScreen(tester);
    await answer(tester);

    await tester.tap(find.text(l10n.tonightAgain));
    await tester.pump();

    expect(filters.length, 2);
  });

  testWidgets('o vazio sem escolhas deve oferecer tentar de novo', (
    tester,
  ) async {
    await pumpScreen(tester);
    await answer(tester, const []);

    expect(find.byType(RetryButton), findsOneWidget);
  });

  testWidgets('o vazio com uma escolha deve oferecer limpar', (tester) async {
    await pumpScreen(tester);
    await answer(tester, const []);
    await tester.tap(find.text(l10n.filterRuntime));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.filterRuntimeUpTo90));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await answer(tester, const []);

    expect([
      find.text(l10n.tonightEmpty),
      find.text(l10n.filterClear),
    ], everyElement(findsOneWidget));
  });

  testWidgets('o erro deve oferecer tentar de novo', (tester) async {
    await pumpScreen(tester);
    response.completeError(const NetworkFailure());
    await tester.pump();
    await tester.pump();

    expect(find.byType(RetryButton), findsOneWidget);
  });

  testWidgets('só os filmes devem ter a duração', (tester) async {
    await pumpScreen(tester, withRuntime: false);

    expect(find.text(l10n.filterRuntime), findsNothing);
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpScreen(tester);
    await answer(tester);

    // O "Ver detalhes" acende com animação.
    await tester.pumpAndSettle();

    await expectAccessible(tester);
  });

  testWidgets('"Sortear outro" não deve sair do lugar durante o sorteio', (
    tester,
  ) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpScreen(tester);
    await answer(tester);
    final before = tester.getCenter(find.text(l10n.tonightAgain));

    await tester.tap(find.text(l10n.tonightAgain));
    await tester.pump();

    expect(tester.getCenter(find.text(l10n.tonightAgain)), before);
  });
}
