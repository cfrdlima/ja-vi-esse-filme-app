import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/widgets/poster_skeleton.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_saga.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/repositories/movie_repository.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/saga_section.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_movie_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  final first = Movie(
    id: 1,
    title: 'Guerra nas Estrelas',
    releaseDate: DateTime(1977, 5, 25),
  );
  final second = Movie(
    id: 2,
    title: 'O Império Contra-Ataca',
    releaseDate: DateTime(1980, 5, 20),
  );
  const undated = Movie(id: 3, title: 'Episódio X');
  late FakeMovieRepository repository;
  late List<Movie> tapped;

  setUp(() {
    repository = FakeMovieRepository();
    tapped = [];
  });

  Future<void> pumpSection(WidgetTester tester) => tester.pumpWidget(
    Provider<MovieRepository>.value(
      value: repository,
      child: testApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SagaSection(
              collectionId: 10,
              movieId: 1,
              onMovieTap: tapped.add,
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> pumpWith(WidgetTester tester, List<Movie> movies) async {
    await pumpSection(tester);
    repository.completeSaga(MovieSaga(movies: movies));
    await tester.pump();
  }

  testWidgets('deve mostrar o skeleton enquanto a coleção carrega', (
    tester,
  ) async {
    await pumpSection(tester);

    expect(
      [find.byType(PosterSkeleton), repository.requestedSagas],
      [
        findsWidgets,
        [10],
      ],
    );
  });

  testWidgets('deve pedir de novo depois do erro', (tester) async {
    await pumpSection(tester);
    repository.failSaga(const NetworkFailure());
    await tester.pump();

    await tester.tap(find.byType(RetryButton));
    await tester.pump();

    expect(repository.requestedSagas, [10, 10]);
  });

  testWidgets('deve sumir quando o TMDB não tem mais a coleção', (
    tester,
  ) async {
    await pumpSection(tester);
    repository.failSaga(const NotFoundFailure());
    await tester.pump();

    expect(find.text(l10n.detailsSagaTitle), findsNothing);
  });

  testWidgets('deve sumir quando o filme está sozinho na coleção', (
    tester,
  ) async {
    await pumpWith(tester, [first]);

    expect(find.text(l10n.detailsSagaTitle), findsNothing);
  });

  testWidgets('deve mostrar o ano de cada filme, e avisar quando não há', (
    tester,
  ) async {
    await pumpWith(tester, [first, second, undated]);

    expect(
      [find.text('1980'), find.text(l10n.sagaNoDate)],
      [findsOneWidget, findsOneWidget],
    );
  });

  testWidgets('deve marcar o filme aberto no lugar do ano', (tester) async {
    await pumpWith(tester, [first, second]);

    expect(
      [find.text(l10n.sagaCurrentMovie), find.text('1977')],
      [findsOneWidget, findsNothing],
    );
  });

  testWidgets('numa saga longa, o filme aberto deve aparecer sem rolar', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await pumpWith(tester, [
      for (var id = 20; id > 1; id--)
        Movie(id: id, title: 'Filme $id', releaseDate: DateTime(1990 - id)),
      Movie(id: 1, title: 'O aberto', releaseDate: DateTime(1991)),
      Movie(id: 30, title: 'O seguinte', releaseDate: DateTime(1992)),
      Movie(id: 31, title: 'O último', releaseDate: DateTime(1993)),
    ]);

    expect(
      tester.getRect(find.text('O aberto')).left,
      inInclusiveRange(0, 320 - 60),
    );
  });

  testWidgets('deve abrir outro filme da saga', (tester) async {
    await pumpWith(tester, [first, second]);

    await tester.tap(find.text(second.title));

    expect(tapped, [second]);
  });

  testWidgets('não deve abrir de novo o filme aberto', (tester) async {
    await pumpWith(tester, [first, second]);

    await tester.tap(find.text(first.title), warnIfMissed: false);

    expect(tapped, isEmpty);
  });

  testWidgets('deve ler o nome e o ano num nó só', (tester) async {
    await pumpWith(tester, [first, second]);

    expect(
      [
        find.bySemanticsLabel('Guerra nas Estrelas, Este filme'),
        find.bySemanticsLabel('O Império Contra-Ataca, 1980'),
      ],
      [findsOneWidget, findsOneWidget],
    );
  });

  for (final (state, respond) in <(String, void Function())>[
    (
      'a saga',
      () =>
          repository.completeSaga(MovieSaga(movies: [first, second, undated])),
    ),
    ('o erro', () => repository.failSaga(const NetworkFailure())),
  ]) {
    testWidgets('$state deve ser acessível com a fonte 2x em 320dp', (
      tester,
    ) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await pumpSection(tester);
      respond();
      await tester.pump();

      await expectAccessible(tester);
    });
  }
}
