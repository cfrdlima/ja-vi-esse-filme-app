import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/details_skeleton.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/widgets/media_kind_selector.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/movie_poster.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person.dart';
import 'package:ja_vi_esse_filme/features/people/presentation/screens/person_screen.dart';
import 'package:ja_vi_esse_filme/features/people/presentation/state/person_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_person_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  const movie = Movie(id: 1, title: 'Aquarius');
  const series = Series(id: 1, name: 'Gabriela');
  final longBiography = 'Atriz brasileira de cinema e televisão. ' * 30;
  late FakePersonRepository repository;
  late List<Movie> tappedMovies;
  late List<Series> tappedSeries;

  setUp(() {
    repository = FakePersonRepository();
    tappedMovies = [];
    tappedSeries = [];
  });

  // Sem foto nem pôster: com URL, o `cached_network_image` pede o
  // `path_provider`, que não existe no teste (decisão 020).
  Person person({
    String name = 'Sônia Braga',
    String biography = '',
    List<Movie> movies = const [],
    List<Series> series = const [],
  }) => Person(
    id: 7,
    name: name,
    biography: biography,
    movieCredits: [for (final title in movies) PersonCredit(title: title)],
    seriesCredits: [for (final title in series) PersonCredit(title: title)],
  );

  Widget screen({int? personId = 7}) => testApp(
    home: ChangeNotifierProvider(
      create: (_) {
        final notifier = PersonNotifier(
          repository: repository,
          personId: personId,
        );
        unawaited(notifier.load());
        return notifier;
      },
      child: PersonScreen(
        onMovieTap: tappedMovies.add,
        onSeriesTap: tappedSeries.add,
      ),
    ),
  );

  Future<void> pumpWith(WidgetTester tester, Person person) async {
    await tester.pumpWidget(screen());
    repository.complete(person);
    await tester.pump();
  }

  testWidgets('deve mostrar o skeleton enquanto carrega', (tester) async {
    await tester.pumpWidget(screen());

    expect(
      tester.widget<DetailsSkeleton>(find.byType(DetailsSkeleton)).label,
      l10n.personLoading,
    );
  });

  testWidgets('deve avisar que a pessoa não existe', (tester) async {
    await tester.pumpWidget(screen());
    repository.fail(const NotFoundFailure());
    await tester.pump();

    expect(find.text(l10n.personNotFound), findsOneWidget);
  });

  testWidgets('deve avisar do id inválido sem gastar pedido', (tester) async {
    await tester.pumpWidget(screen(personId: null));
    await tester.pump();

    expect(
      [find.text(l10n.personNotFound), repository.requestedIds],
      [findsOneWidget, isEmpty],
    );
  });

  testWidgets('deve tentar de novo depois do erro', (tester) async {
    await tester.pumpWidget(screen());
    repository.fail(const NetworkFailure());
    await tester.pump();

    await tester.tap(find.byType(RetryButton));
    await tester.pump();

    expect(repository.requestedIds, [7, 7]);
  });

  testWidgets('deve mostrar o nome na barra e no cabeçalho', (tester) async {
    await pumpWith(tester, person());

    expect(find.text('Sônia Braga'), findsNWidgets(2));
  });

  testWidgets('deve dar um nome à pessoa sem nome', (tester) async {
    await pumpWith(tester, person(name: ''));

    expect(find.text(l10n.personUnnamed), findsNWidgets(2));
  });

  testWidgets('deve ler a foto como imagem da pessoa', (tester) async {
    await pumpWith(tester, person());

    expect(
      find.bySemanticsLabel(l10n.personPhotoOf('Sônia Braga')),
      findsOneWidget,
    );
  });

  group('biografia', () {
    testWidgets('deve sumir quando não há nenhuma', (tester) async {
      await pumpWith(tester, person());

      expect(find.text(l10n.personBiographyTitle), findsNothing);
    });

    testWidgets('curta não deve oferecer "Ler mais"', (tester) async {
      await pumpWith(tester, person(biography: 'Atriz.'));

      expect(
        [find.text('Atriz.'), find.text(l10n.readMore)],
        [findsOneWidget, findsNothing],
      );
    });

    testWidgets('longa deve abrir inteira e voltar a recolher', (tester) async {
      await pumpWith(tester, person(biography: longBiography));
      double height() => tester.getSize(find.text(longBiography)).height;
      final collapsed = height();

      await tester.tap(find.text(l10n.readMore));
      await tester.pump();
      final expanded = height();
      await tester.ensureVisible(find.text(l10n.readLess));
      await tester.pump();
      await tester.tap(find.text(l10n.readLess));
      await tester.pump();

      expect((expanded > collapsed, height()), (true, collapsed));
    });
  });

  group('filmes e séries', () {
    testWidgets('deve começar nos filmes', (tester) async {
      await pumpWith(tester, person(movies: [movie], series: [series]));

      expect(
        [find.byType(MoviePoster), find.byType(SeriesPoster)],
        [findsOneWidget, findsNothing],
      );
    });

    testWidgets('deve trocar para as séries no seletor', (tester) async {
      await pumpWith(tester, person(movies: [movie], series: [series]));

      await tester.tap(find.text(l10n.mediaKindSeries));
      await tester.pump();

      expect(
        [find.byType(MoviePoster), find.byType(SeriesPoster)],
        [findsNothing, findsOneWidget],
      );
    });

    testWidgets('só com séries deve mostrá-las sem o seletor', (tester) async {
      await pumpWith(tester, person(series: [series]));

      expect(
        [
          find.byType(MediaKindSelector),
          find.text(l10n.mediaKindSeries),
          find.byType(SeriesPoster),
        ],
        [findsNothing, findsOneWidget, findsOneWidget],
      );
    });

    testWidgets('sem nenhum título deve dizer isso', (tester) async {
      await pumpWith(tester, person());

      expect(find.text(l10n.personNoTitles), findsOneWidget);
    });

    testWidgets('deve avisar o filme tocado', (tester) async {
      await pumpWith(tester, person(movies: [movie]));

      await tester.tap(find.byType(MoviePoster));

      expect(tappedMovies, [movie]);
    });

    testWidgets('deve avisar a série tocada', (tester) async {
      await pumpWith(tester, person(series: [series]));

      await tester.tap(find.byType(SeriesPoster));

      expect(tappedSeries, [series]);
    });
  });

  for (final largeText in [false, true]) {
    testWidgets('deve ser acessível em 320dp com a fonte '
        '${largeText ? '2x' : 'normal'}', (tester) async {
      useNarrowPhone(tester);
      if (largeText) useLargeFont(tester);

      await pumpWith(
        tester,
        person(biography: longBiography, movies: [movie], series: [series]),
      );

      await expectAccessible(tester);
    });
  }
}
