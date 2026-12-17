import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/core/theme/app_motion.dart';
import 'package:ja_vi_esse_filme/core/widgets/media_kind_selector.dart';
import 'package:ja_vi_esse_filme/core/widgets/poster_skeleton.dart';
import 'package:ja_vi_esse_filme/core/widgets/state_fade_in.dart';
import 'package:ja_vi_esse_filme/features/discover/presentation/screens/discover_screen.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_category.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/state/category_movies_notifier.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/state/discover_notifier.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/movie_poster.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/poster_hero.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/series_discover_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_movie_repository.dart';
import '../../../../helpers/fake_series_repository.dart';
import '../../../../helpers/state_entrance.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late FakeMovieRepository repository;
  late DiscoverNotifier discover;
  // A lista dos em alta, que abre carregando.
  late CategoryMoviesNotifier notifier;
  final created = <DiscoverNotifier>[];

  setUp(() => repository = FakeMovieRepository());

  tearDown(() {
    for (final notifier in created) {
      notifier.dispose();
    }
    created.clear();
  });

  // Criado dentro do testWidgets, e não no setUp: o primeiro pedido nasce na
  // zona do teste, e o pump entrega a resposta do fake.
  DiscoverNotifier createDiscover() {
    discover = DiscoverNotifier(repository: repository);
    notifier = discover.current;
    created.add(discover);
    return discover;
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        home: ChangeNotifierProvider.value(
          value: createDiscover(),
          child: const DiscoverScreen(),
        ),
      ),
    );
  }

  Future<void> loadFirstPage(
    WidgetTester tester, {
    int count = 2,
    int totalPages = 3,
  }) async {
    repository.complete(
      moviePage(page: 1, count: count, totalPages: totalPages),
    );
    await tester.pump();
  }

  testWidgets('deve mostrar o título da tela', (tester) async {
    await pumpScreen(tester);

    expect(find.text(l10n.discoverTitle), findsOneWidget);
  });

  group('seletor de categoria', () {
    bool isSelected(WidgetTester tester, String label) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
        .selected;

    testWidgets('deve oferecer as quatro categorias', (tester) async {
      await pumpScreen(tester);

      final labels = tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .map((chip) => (chip.label as Text).data);
      expect(labels, [
        l10n.categoryTrending,
        l10n.categoryNowPlaying,
        l10n.categoryUpcoming,
        l10n.categoryTopRated,
      ]);
    });

    testWidgets('deve marcar os em alta ao abrir', (tester) async {
      await pumpScreen(tester);

      expect(isSelected(tester, l10n.categoryTrending), isTrue);
    });

    testWidgets('deve carregar a categoria tocada', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.text(l10n.categoryNowPlaying));
      await tester.pump();

      expect(repository.requestedCategories.last, MovieCategory.nowPlaying);
    });

    testWidgets('deve marcar a categoria tocada', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.text(l10n.categoryTopRated));
      await tester.pump();

      expect(isSelected(tester, l10n.categoryTopRated), isTrue);
    });

    testWidgets('deve mostrar os filmes da categoria tocada', (tester) async {
      await pumpScreen(tester);
      await loadFirstPage(tester, totalPages: 1);

      await tester.tap(find.text(l10n.categoryTopRated));
      await tester.pump();
      repository.complete(moviePage(page: 1, count: 3));
      await tester.pump();

      expect(find.byType(MoviePoster), findsNWidgets(3));
    });

    testWidgets('deve voltar aos filmes já carregados da categoria', (
      tester,
    ) async {
      await pumpScreen(tester);
      await loadFirstPage(tester);
      await tester.tap(find.text(l10n.categoryTopRated));
      await tester.pump();

      await tester.tap(find.text(l10n.categoryTrending));
      await tester.pump();

      expect(find.byType(MoviePoster), findsNWidgets(2));
    });

    testWidgets('deve voltar à rolagem em que a categoria estava', (
      tester,
    ) async {
      await pumpScreen(tester);
      await loadFirstPage(tester, count: 40, totalPages: 1);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();
      await tester.tap(find.text(l10n.categoryTopRated));
      await tester.pump();

      await tester.tap(find.text(l10n.categoryTrending));
      await tester.pump();

      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.pixels, greaterThan(0));
    });

    // Mede com a Inter de verdade: a fonte padrão dos testes (Ahem) desenha
    // cada letra como um quadrado e alargaria os chips.
    testWidgets('deve caber numa linha num celular de 412dp', (tester) async {
      await tester.runAsync(
        () =>
            (FontLoader('Inter')..addFont(
                  Future.value(
                    ByteData.sublistView(
                      File('assets/fonts/Inter-Variable.ttf').readAsBytesSync(),
                    ),
                  ),
                ))
                .load(),
      );
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpScreen(tester);

      final rows = tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .map((chip) => tester.getTopLeft(find.byWidget(chip)).dy)
          .toSet();
      expect(rows, hasLength(1));
    });

    testWidgets('não deve vazar com fonte 1.5x numa tela estreita', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: testApp(
            home: ChangeNotifierProvider.value(
              value: createDiscover(),
              child: const DiscoverScreen(),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('carregando', () {
    testWidgets('deve mostrar o skeleton da grade, sem spinner', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.byType(PosterSkeleton), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('deve parar o pulso com o reduzir movimento', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: testApp(
            home: ChangeNotifierProvider.value(
              value: createDiscover(),
              child: const DiscoverScreen(),
            ),
          ),
        ),
      );

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('deve anunciar o carregamento ao leitor de tela', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);

      expect(find.bySemanticsLabel(l10n.moviesLoading), findsOneWidget);
      semantics.dispose();
    });
  });

  // O Android pode fazer o primeiro layout com a janela ainda sem largura;
  // com o padding, a grade ficaria com largura negativa.
  group('largura mínima', () {
    Future<void> pumpNarrow(WidgetTester tester) => tester.pumpWidget(
      testApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 20,
            child: ChangeNotifierProvider.value(
              value: createDiscover(),
              child: const DiscoverScreen(),
            ),
          ),
        ),
      ),
    );

    testWidgets('não deve quebrar o skeleton sem largura', (tester) async {
      await pumpNarrow(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('não deve quebrar a grade sem largura', (tester) async {
      await pumpNarrow(tester);
      await loadFirstPage(tester);

      expect(tester.takeException(), isNull);
    });
  });

  group('vazio', () {
    testWidgets('deve explicar que não há filmes', (tester) async {
      await pumpScreen(tester);
      await loadFirstPage(tester, count: 0, totalPages: 0);

      expect(find.text(l10n.discoverEmpty), findsOneWidget);
    });

    testWidgets('deve carregar de novo ao tocar em tentar de novo', (
      tester,
    ) async {
      await pumpScreen(tester);
      await loadFirstPage(tester, count: 0, totalPages: 0);

      await tester.tap(find.text(l10n.retry));
      await tester.pump();

      expect(repository.requestedPages, [1, 1]);
    });
  });

  group('erro', () {
    Future<void> failFirstPage(WidgetTester tester, Failure failure) async {
      repository.fail(failure);
      await tester.pump();
    }

    testWidgets('deve mostrar a mensagem da falha', (tester) async {
      await pumpScreen(tester);
      await failFirstPage(tester, const NetworkFailure());

      expect(find.text(l10n.failureNetwork), findsOneWidget);
    });

    testWidgets('deve carregar de novo ao tocar em tentar de novo', (
      tester,
    ) async {
      await pumpScreen(tester);
      await failFirstPage(tester, const NetworkFailure());

      await tester.tap(find.text(l10n.retry));
      await tester.pump();

      expect(repository.requestedPages, [1, 1]);
    });

    testWidgets('deve esperar o retryAfter do 429 antes de tentar de novo', (
      tester,
    ) async {
      await pumpScreen(tester);
      await failFirstPage(
        tester,
        const RateLimitFailure(retryAfter: Duration(seconds: 5)),
      );

      expect(find.text(l10n.retryIn(5)), findsOneWidget);
    });

    testWidgets('deve liberar o tentar de novo quando a espera acaba', (
      tester,
    ) async {
      await pumpScreen(tester);
      await failFirstPage(
        tester,
        const RateLimitFailure(retryAfter: Duration(seconds: 5)),
      );

      await tester.pump(const Duration(seconds: 5));

      expect(find.text(l10n.retry), findsOneWidget);
    });

    testWidgets('não deve vazar com fonte 1.5x', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: testApp(
            home: ChangeNotifierProvider.value(
              value: createDiscover(),
              child: const DiscoverScreen(),
            ),
          ),
        ),
      );
      await failFirstPage(tester, const RateLimitFailure());

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.failureRateLimit), findsOneWidget);
    });
  });

  group('transição entre estados', () {
    Finder entering(Finder content) =>
        find.ancestor(of: content, matching: find.byType(StateFadeIn));

    testWidgets('deve animar a troca do carregando para o erro', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.pump(AppMotion.medium);

      repository.fail(const NetworkFailure());
      await tester.pump();

      expect(
        entranceOpacity(tester, find.text(l10n.failureNetwork)),
        lessThan(1),
      );
    });

    testWidgets('deve entrar o skeleton com transição', (tester) async {
      await pumpScreen(tester);

      expect(entering(find.byType(PosterSkeleton).first), findsOneWidget);
    });

    testWidgets('deve entrar o vazio com transição', (tester) async {
      await pumpScreen(tester);
      await loadFirstPage(tester, count: 0, totalPages: 0);

      expect(entering(find.text(l10n.discoverEmpty)), findsOneWidget);
    });

    testWidgets('deve entrar o erro com transição', (tester) async {
      await pumpScreen(tester);
      repository.fail(const NetworkFailure());
      await tester.pump();

      expect(entering(find.text(l10n.failureNetwork)), findsOneWidget);
    });

    testWidgets('deve entrar a grade com transição', (tester) async {
      await pumpScreen(tester);
      await loadFirstPage(tester);

      expect(entering(find.byType(MoviePoster).first), findsOneWidget);
    });

    testWidgets('deve deixar o seletor de categoria fora da transição', (
      tester,
    ) async {
      await pumpScreen(tester);
      await loadFirstPage(tester);

      expect(entering(find.byType(ChoiceChip).first), findsNothing);
    });
  });

  group('sucesso', () {
    testWidgets('deve mostrar um pôster por filme', (tester) async {
      await pumpScreen(tester);
      await loadFirstPage(tester);

      expect(find.byType(MoviePoster), findsNWidgets(2));
    });

    testWidgets('deve pôr cada pôster num Hero com a tag do filme', (
      tester,
    ) async {
      await pumpScreen(tester);
      await loadFirstPage(tester);

      final heroes = tester.widgetList<PosterHero>(
        find.ancestor(
          of: find.byType(MoviePoster),
          matching: find.byType(PosterHero),
        ),
      );
      expect(heroes.map((hero) => hero.movieId), [100, 101]);
    });

    testWidgets('deve mostrar o progresso da próxima página no rodapé', (
      tester,
    ) async {
      await pumpScreen(tester);
      await loadFirstPage(tester);

      unawaited(notifier.loadMore());
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('deve oferecer tentar de novo quando a próxima página falha', (
      tester,
    ) async {
      await pumpScreen(tester);
      await loadFirstPage(tester);
      final failed = notifier.loadMore();
      repository.fail(const NetworkFailure());
      await failed;
      await tester.pump();

      await tester.tap(find.text(l10n.retry));
      await tester.pump();

      expect(find.text(l10n.loadMoreFailed), findsNothing);
      expect(repository.requestedPages, [1, 2, 2]);
    });

    testWidgets('deve esperar o retryAfter do 429 no rodapé', (tester) async {
      await pumpScreen(tester);
      await loadFirstPage(tester);
      final failed = notifier.loadMore();
      repository.fail(const RateLimitFailure(retryAfter: Duration(seconds: 4)));
      await failed;
      await tester.pump();

      expect(find.text(l10n.retryIn(4)), findsOneWidget);
    });

    testWidgets('deve pedir a próxima página ao rolar perto do fim', (
      tester,
    ) async {
      await pumpScreen(tester);
      await loadFirstPage(tester, count: 40);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pump();

      expect(repository.requestedPages, [1, 2]);
    });

    testWidgets(
      'deve pedir a próxima página quando a primeira não enche a tela',
      (tester) async {
        await pumpScreen(tester);
        await loadFirstPage(tester, count: 2);
        await tester.pump();

        expect(repository.requestedPages, [1, 2]);
      },
    );

    testWidgets('não deve vazar o rodapé de falha com fonte 1.5x', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: testApp(
            home: ChangeNotifierProvider.value(
              value: createDiscover(),
              child: const DiscoverScreen(),
            ),
          ),
        ),
      );
      await loadFirstPage(tester);
      await tester.pump();
      repository.fail(const NetworkFailure());
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.loadMoreFailed), findsOneWidget);
    });

    testWidgets('não deve pedir a próxima página sem rolar', (tester) async {
      await pumpScreen(tester);
      await loadFirstPage(tester, count: 40);

      expect(repository.requestedPages, [1]);
    });
  });

  // Celular deitado ou fonte grande: o seletor e os chips presos no topo não
  // deixariam lugar para os pôsteres.
  group('pouca altura', () {
    Future<void> pumpLow(WidgetTester tester, {double height = 200}) async {
      tester.view
        ..physicalSize = Size(640, height)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      useLargeFont(tester);
      await pumpScreen(tester);
    }

    final states = <String, Future<void> Function(WidgetTester)>{
      'carregando': (_) async {},
      'no sucesso': (tester) => loadFirstPage(tester, totalPages: 1),
      'no vazio': (tester) => loadFirstPage(tester, count: 0, totalPages: 0),
      'no erro': (tester) async {
        repository.fail(const NetworkFailure());
        await tester.pump();
      },
    };
    for (final MapEntry(key: state, value: reach) in states.entries) {
      testWidgets('não deve vazar $state', (tester) async {
        await pumpLow(tester);
        await reach(tester);

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('deve rolar o seletor junto com a grade', (tester) async {
      await pumpLow(tester, height: 360);
      await loadFirstPage(tester, count: 40, totalPages: 1);

      await tester.ensureVisible(find.byType(MoviePoster).first);
      await tester.pump();

      expect(find.byType(MediaKindSelector).hitTestable(), findsNothing);
      expect(find.byType(MoviePoster).hitTestable(), findsWidgets);
    });

    testWidgets('deve mostrar o tentar de novo ao rolar', (tester) async {
      await pumpLow(tester);
      repository.fail(const NetworkFailure());
      await tester.pump();

      await tester.ensureVisible(find.text(l10n.retry));
      await tester.pump();
      await tester.tap(find.text(l10n.retry));
      await tester.pump();

      expect(repository.requestedPages, [1, 1]);
    });

    testWidgets('deve manter o seletor à vista ao trocar de categoria', (
      tester,
    ) async {
      await pumpLow(tester);
      await loadFirstPage(tester, count: 40, totalPages: 1);

      await tester.tap(find.text(l10n.categoryNowPlaying));
      await tester.pump();

      expect(find.byType(MediaKindSelector).hitTestable(), findsOneWidget);
    });
  });

  testWidgets('deve manter o seletor no topo num celular em pé', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpScreen(tester);
    await loadFirstPage(tester, count: 40, totalPages: 1);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pump();

    expect(find.byType(MediaKindSelector).hitTestable(), findsOneWidget);
  });

  // Testes de caracterização (decisão 020): a tela já passava na auditoria.
  group('acessibilidade num celular estreito', () {
    final states = <String, Future<void> Function(WidgetTester)>{
      'no sucesso': (tester) => loadFirstPage(tester, totalPages: 1),
      'no vazio': (tester) => loadFirstPage(tester, count: 0, totalPages: 0),
      'no erro': (tester) async {
        repository.fail(const NetworkFailure());
        await tester.pump();
      },
    };
    for (final MapEntry(key: state, value: reach) in states.entries) {
      testWidgets('deve ser acessível $state', (tester) async {
        useNarrowPhone(tester);
        await pumpScreen(tester);
        await reach(tester);

        await expectAccessible(tester);
      });

      testWidgets('deve ser acessível $state com a fonte 2x', (tester) async {
        useNarrowPhone(tester);
        useLargeFont(tester);
        await pumpScreen(tester);
        await reach(tester);

        await expectAccessible(tester);
      });
    }
  });

  group('séries', () {
    late FakeSeriesRepository seriesRepository;
    final createdSeries = <SeriesDiscoverNotifier>[];

    setUp(() => seriesRepository = FakeSeriesRepository());

    tearDown(() {
      for (final notifier in createdSeries) {
        notifier.dispose();
      }
      createdSeries.clear();
    });

    Future<void> pumpBoth(WidgetTester tester) => tester.pumpWidget(
      testApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: createDiscover()),
            // Preguiçoso, como no router: nasce na primeira leitura.
            ListenableProvider(
              create: (_) {
                final notifier = SeriesDiscoverNotifier(
                  repository: seriesRepository,
                );
                createdSeries.add(notifier);
                return notifier;
              },
            ),
          ],
          child: const DiscoverScreen(),
        ),
      ),
    );

    Future<void> openSeries(WidgetTester tester) async {
      await tester.tap(find.text(l10n.mediaKindSeries));
      await tester.pump();
    }

    Future<void> openLoadedSeries(WidgetTester tester, {int count = 2}) async {
      await openSeries(tester);
      seriesRepository.complete(
        seriesPage(page: 1, count: count, totalPages: 1),
      );
      await tester.pump();
    }

    testWidgets('deve abrir em filmes', (tester) async {
      await pumpBoth(tester);

      final selector = tester.widget<MediaKindSelector>(
        find.byType(MediaKindSelector),
      );
      expect(selector.selected, MediaKind.movies);
    });

    testWidgets('não deve pedir séries antes de abrir Séries', (tester) async {
      await pumpBoth(tester);

      expect(seriesRepository.requestedCategories, isEmpty);
    });

    testWidgets('deve pedir as em alta ao abrir Séries', (tester) async {
      await pumpBoth(tester);
      await openSeries(tester);

      expect(seriesRepository.requestedCategories, [SeriesCategory.trending]);
    });

    testWidgets('deve oferecer as três categorias de séries', (tester) async {
      await pumpBoth(tester);
      await openSeries(tester);

      final labels = tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .map((chip) => (chip.label as Text).data);
      expect(labels, [
        l10n.categoryTrending,
        l10n.categoryOnTheAir,
        l10n.categoryTopRated,
      ]);
    });

    testWidgets('deve carregar a categoria tocada', (tester) async {
      await pumpBoth(tester);
      await openSeries(tester);

      await tester.tap(find.text(l10n.categoryOnTheAir));
      await tester.pump();

      expect(
        seriesRepository.requestedCategories.last,
        SeriesCategory.onTheAir,
      );
    });

    testWidgets('deve mostrar o skeleton enquanto carrega', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpBoth(tester);
      await openSeries(tester);

      expect(find.byType(PosterSkeleton), findsWidgets);
      expect(find.bySemanticsLabel(l10n.seriesLoading), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('deve mostrar um pôster por série', (tester) async {
      await pumpBoth(tester);
      await openLoadedSeries(tester, count: 3);

      expect(find.byType(SeriesPoster), findsNWidgets(3));
      expect(find.byType(MoviePoster), findsNothing);
    });

    testWidgets('deve explicar que não há séries', (tester) async {
      await pumpBoth(tester);
      await openLoadedSeries(tester, count: 0);

      expect(find.text(l10n.discoverSeriesEmpty), findsOneWidget);
    });

    testWidgets('deve tentar de novo depois de uma falha', (tester) async {
      await pumpBoth(tester);
      await openSeries(tester);
      seriesRepository.fail(const NetworkFailure());
      await tester.pump();

      await tester.tap(find.text(l10n.retry));
      await tester.pump();

      expect(seriesRepository.requestedPages, [1, 1]);
    });

    testWidgets('deve voltar a Filmes no ponto em que estava', (tester) async {
      await pumpBoth(tester);
      await loadFirstPage(tester, count: 40, totalPages: 1);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();
      await openLoadedSeries(tester);

      await tester.tap(find.text(l10n.mediaKindMovies));
      await tester.pump();

      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.pixels, greaterThan(0));
      expect(repository.requestedPages, [1]);
    });

    double scrollOffset(WidgetTester tester) => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          ),
        )
        .position
        .pixels;

    testWidgets('deve abrir Séries no topo depois de rolar Filmes', (
      tester,
    ) async {
      await pumpBoth(tester);
      await loadFirstPage(tester, count: 40, totalPages: 1);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();

      await openLoadedSeries(tester, count: 40);

      expect(scrollOffset(tester), 0);
    });

    testWidgets('deve voltar a Séries no ponto em que estava', (tester) async {
      await pumpBoth(tester);
      await openLoadedSeries(tester, count: 40);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();
      await tester.tap(find.text(l10n.mediaKindMovies));
      await tester.pump();

      await openSeries(tester);

      expect(scrollOffset(tester), greaterThan(0));
      expect(seriesRepository.requestedPages, [1]);
    });

    for (final large in [false, true]) {
      testWidgets(
        'deve ser acessível num celular estreito${large ? ' com a fonte 2x' : ''}',
        (tester) async {
          useNarrowPhone(tester);
          if (large) useLargeFont(tester);
          await pumpBoth(tester);
          await openLoadedSeries(tester);
          // A cor do segmento muda com animação; o contraste vale no fim dela.
          await tester.pump(const Duration(seconds: 1));

          await expectAccessible(tester);
        },
      );
    }
  });

  testWidgets('o botão flutuante não deve cobrir o "Tentar de novo" do fim', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await pumpScreen(tester);
    await loadFirstPage(tester, count: 20);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
    await tester.pump();
    repository.fail(const NetworkFailure());
    await tester.pump();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
    await tester.pumpAndSettle();

    expect(
      tester
          .getRect(find.text(l10n.retry))
          .overlaps(tester.getRect(find.byType(FloatingActionButton))),
      isFalse,
    );
  });
}
