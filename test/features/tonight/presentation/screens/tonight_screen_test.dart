import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';
import 'package:ja_vi_esse_filme/core/widgets/media_kind_selector.dart';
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
  // Com a fonte de verdade: a dos testes é bem mais larga.
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await inter.load();
  });

  final l10n = lookupAppLocalizations(AppLocale.locale);
  late Completer<PagedResult<Suggestion>> response;
  late List<TitleFilter> filters;
  late List<Suggestion> opened;
  late List<(MediaKind, TitleFilter)> switches;

  setUp(() {
    filters = [];
    opened = [];
    switches = [];
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    MediaKind kind = MediaKind.movies,
  }) => tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              MyStreamingsNotifier(repository: FakeMyStreamingsRepository()),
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
              now: () => DateTime(2026, 12, 21),
            );
            unawaited(notifier.draw());
            return notifier;
          },
        ),
      ],
      child: testApp(
        home: TonightScreen<MovieGenre>(
          genres: MovieGenre.values,
          animation: MovieGenre.animation,
          genreLabelOf: (genre) => movieGenreLabel(l10n, genre),
          kind: kind,
          selectorKey: GlobalKey(),
          onKindSelected: (kind, shared) => switches.add((kind, shared)),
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
        totalPages: items?.isEmpty ?? false ? 0 : 1,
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

  testWidgets('deve abrir com o tipo marcado no seletor, e avisar a troca', (
    tester,
  ) async {
    await pumpScreen(tester);
    final selector = tester.widget<MediaKindSelector>(
      find.byType(MediaKindSelector),
    );

    await tester.tap(find.text(l10n.mediaKindSeries));

    expect(
      [selector.selected, switches.single.$1, switches.single.$2],
      [MediaKind.movies, MediaKind.series, const TitleFilter()],
    );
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
    await tester.tap(find.text(l10n.filterMore));
    await tester.pumpAndSettle();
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

  testWidgets('deve abrir com a nota mínima à vista e os menos usados em '
      '"Mais filtros"', (tester) async {
    await pumpScreen(tester);

    expect(
      [
        l10n.streamingsTitle,
        l10n.filterGenre,
        l10n.filterCountry,
        l10n.filterRatingAtLeast(7),
        l10n.filterMore,
        l10n.filterDecade,
      ].map((label) => find.text(label).evaluate().length),
      [1, 1, 1, 1, 1, 0],
    );
  });

  for (final (kind, only, other) in [
    (
      MediaKind.movies,
      [l10n.filterRuntime, l10n.filterAge, l10n.filterStudio],
      l10n.filterNetwork,
    ),
    (MediaKind.series, [l10n.filterNetwork], l10n.filterRuntime),
  ]) {
    testWidgets('"Mais filtros" deve ter os da Buscar em ${kind.name}', (
      tester,
    ) async {
      await pumpScreen(tester, kind: kind);
      await answer(tester);

      await tester.tap(find.text(l10n.filterMore));
      await tester.pumpAndSettle();

      expect(
        [l10n.filterDecade, l10n.filterTheme, ...only].map(find.text),
        everyElement(findsOneWidget),
      );
      expect(find.text(other), findsNothing);
    });
  }

  testWidgets('"Mais filtros" aberto deve continuar aberto depois de rolar até '
      'o fim e voltar', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpScreen(tester);
    await answer(tester);
    await tester.ensureVisible(find.text(l10n.filterMore));
    await tester.tap(find.text(l10n.filterMore));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await tester.pumpAndSettle();

    expect(find.text(l10n.filterDecade), findsOneWidget);
  });

  testWidgets('tirar a nota mínima deve sortear com qualquer nota', (
    tester,
  ) async {
    await pumpScreen(tester);
    await answer(tester);

    await tester.tap(find.text(l10n.filterRatingAtLeast(7)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.filterRatingAny));
    await tester.pump();

    expect(filters.last, const TitleFilter(knownOnly: true));
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpScreen(tester);
    await answer(tester);
    await tester.tap(find.text(l10n.filterMore));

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

  // O celular do usuário (412 × 893dp), sem a barra de status, a dos botões do
  // Android e a das abas, que ficam fora desta tela.
  for (final (choices, genre, country, noAnimation) in [
    ('sem escolha', null, null, false),
    // Os nomes compridos quebram os filtros em quatro linhas.
    (
      'com escolhas de nome comprido',
      MovieGenre.scienceFiction,
      OriginCountry.unitedStates,
      true,
    ),
  ]) {
    testWidgets('com todos os filtros à vista, $choices, o título, o ano e a '
        'nota devem caber sem rolar', (tester) async {
      const statusBar = 40.0, androidButtons = 48.0, tabs = 80.0;
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(
          412,
          893 - statusBar - androidButtons - tabs,
        );
      addTearDown(tester.view.reset);
      final gatola = [
        Suggestion(
          id: 7,
          title: 'O Gatola da Cartola',
          date: DateTime(2000, 9, 15),
          voteAverage: 7.1,
        ),
      ];
      await pumpScreen(tester);
      await answer(tester, gatola);
      if (genre != null) {
        tester
            .element(find.byType(MediaKindSelector))
            .read<TonightNotifier<MovieGenre>>()
          ..selectGenre(genre)
          ..applyFilter(
            TitleFilter(
              rating: MinimumRating.seven,
              country: country,
              knownOnly: true,
              noAnimation: noAnimation,
            ),
          );
        await answer(tester, gatola);
      }
      await tester.tap(find.text(l10n.filterMore));
      await tester.pumpAndSettle();

      expect(
        tester.getBottomLeft(find.text('2000')).dy,
        lessThan(tester.getTopLeft(find.byType(FilledButton)).dy - 16),
      );
    });
  }

  group('com "Mais filtros" aberto e a fonte 2x em 320dp', () {
    const title = 'O Auto da Compadecida de Nome Bem Comprido';

    Future<void> openAllFilters(WidgetTester tester) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await pumpScreen(tester);
      await answer(tester);
      await tester.ensureVisible(find.text(l10n.filterMore));
      await tester.tap(find.text(l10n.filterMore));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
    }

    testWidgets('"Sortear outro" deve rolar até o título sorteado', (
      tester,
    ) async {
      await openAllFilters(tester);

      await tester.tap(find.text(l10n.tonightAgain));
      await answer(tester);
      await tester.pumpAndSettle();

      expect(
        tester.getBottomLeft(find.text(title)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(FilledButton)).dy),
      );
    });

    testWidgets('trocar um filtro não deve rolar', (tester) async {
      await openAllFilters(tester);
      final before = tester.getTopLeft(find.text(l10n.streamingsTitle));

      await tester.tap(find.text(l10n.filterGenre));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.genreAction).last);
      await tester.pump(const Duration(seconds: 1));
      await answer(tester);
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text(l10n.streamingsTitle)), before);
    });
  });

  group('sem desenhos', () {
    TonightNotifier<MovieGenre> notifierOf(WidgetTester tester) => tester
        .element(find.byType(MediaKindSelector))
        .read<TonightNotifier<MovieGenre>>();

    testWidgets('ligar deve sortear sem desenhos', (tester) async {
      await pumpScreen(tester);
      await answer(tester);

      await tester.tap(find.text(l10n.filterNoAnimation));
      await tester.pump();

      expect(filters.last.noAnimation, isTrue);
    });

    testWidgets('a troca de tipo deve levar o sem desenhos', (tester) async {
      await pumpScreen(tester);
      await answer(tester);
      await tester.tap(find.text(l10n.filterNoAnimation));
      await tester.pump();

      await tester.tap(find.text(l10n.mediaKindSeries));

      expect(switches.single.$2.noAnimation, isTrue);
    });

    testWidgets('com a Animação escolhida, o chip não deve aparecer', (
      tester,
    ) async {
      await pumpScreen(tester);
      await answer(tester);

      notifierOf(tester).selectGenre(MovieGenre.animation);
      await tester.pump();

      expect(find.text(l10n.filterNoAnimation), findsNothing);
    });

    testWidgets('ligado, a Animação não deve estar entre os gêneros', (
      tester,
    ) async {
      await pumpScreen(tester);
      await answer(tester);
      await tester.tap(find.text(l10n.filterNoAnimation));
      await tester.pump();
      await answer(tester);

      await tester.tap(find.text(l10n.filterGenre));
      await tester.pumpAndSettle();

      expect(find.text(l10n.genreAnimation), findsNothing);
    });

    testWidgets('ligado, os outros gêneros devem continuar na folha', (
      tester,
    ) async {
      await pumpScreen(tester);
      await answer(tester);
      await tester.tap(find.text(l10n.filterNoAnimation));
      await tester.pump();
      await answer(tester);

      await tester.tap(find.text(l10n.filterGenre));
      await tester.pumpAndSettle();

      expect(find.text(l10n.genreComedy), findsOneWidget);
    });
  });
}
