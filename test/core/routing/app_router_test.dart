import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ja_vi_esse_filme/core/details/cast_member.dart';
import 'package:ja_vi_esse_filme/core/details/cast_member_card.dart';
import 'package:ja_vi_esse_filme/core/details/recommended_card.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/media/by_media_kind.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/core/routing/app_router.dart';
import 'package:ja_vi_esse_filme/core/routing/app_routes.dart';
import 'package:ja_vi_esse_filme/core/theme/app_sizes.dart';
import 'package:ja_vi_esse_filme/features/about/presentation/screens/about_screen.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/entities/auth_state.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/repositories/auth_repository.dart';
import 'package:ja_vi_esse_filme/features/auth/presentation/state/session_notifier.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/presentation/state/crash_reporting_consent_notifier.dart';
import 'package:ja_vi_esse_filme/features/discover/presentation/screens/discover_screen.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_genre.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/screens/explore_movies_screen.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/screens/movie_details_screen.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/movie_poster.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person_summary.dart';
import 'package:ja_vi_esse_filme/features/people/presentation/screens/person_screen.dart';
import 'package:ja_vi_esse_filme/features/search/presentation/screens/search_screen.dart';
import 'package:ja_vi_esse_filme/features/search/presentation/state/search_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/season.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/screens/explore_series_screen.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/screens/series_details_screen.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/features/shelf/data/repositories/unavailable_shelf_repository.dart';
import 'package:ja_vi_esse_filme/features/shelf/data/sources/tmdb_movie_copy_source.dart';
import 'package:ja_vi_esse_filme/features/shelf/data/sources/tmdb_series_copy_source.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_entry.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/movie_lists_repository.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/shelf_repository.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/title_copy_source.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/screens/movie_list_screen.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/screens/shelf_screen.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/screens/streamings_screen.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/my_streamings_notifier.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../helpers/back_navigation.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_crash_reporting_repository.dart';
import '../../helpers/fake_movie_lists_repository.dart';
import '../../helpers/fake_my_streamings_repository.dart';
import '../../helpers/fake_shelf_repository.dart';
import '../../helpers/stub_movie_repository.dart';
import '../../helpers/stub_person_repository.dart';
import '../../helpers/stub_series_repository.dart';
import '../../helpers/stub_streaming_services_repository.dart';
import '../../helpers/test_app.dart';

Future<GoRouter> pumpAppRouter(
  WidgetTester tester, {
  TextScaler textScaler = TextScaler.noScaling,
  List<Movie> movies = const [],
  List<PersonSummary> people = const [],
  List<Series> series = const [],
  List<Movie> recommendedMovies = const [],
  List<Series> recommendedSeries = const [],
  List<CastMember> cast = const [],
  List<Movie> sagaMovies = const [],
  List<SeasonSummary> seasons = const [],
  String appVersion = '',
  ByMediaKind<ShelfRepository>? shelves,
  StubMovieRepository? movieRepository,
  StubSeriesRepository? seriesRepository,
}) async {
  final router = createAppRouter(
    movieRepository:
        movieRepository ??
        StubMovieRepository(
          movies: movies,
          recommended: recommendedMovies,
          cast: cast,
          sagaMovies: sagaMovies,
        ),
    seriesRepository:
        seriesRepository ??
        StubSeriesRepository(
          series: series,
          recommended: recommendedSeries,
          cast: cast,
          seasons: seasons,
        ),
    personRepository: StubPersonRepository(
      movies: movies,
      series: series,
      people: people,
    ),
    streamingServicesRepository: StubStreamingServicesRepository(),
    appVersion: appVersion,
  );
  addTearDown(router.dispose);
  // Já deslogada: a conta carregando pulsaria o skeleton para sempre, e o
  // `pumpAndSettle` não terminaria.
  final account = FakeAuthRepository()..emit(const SignedOut());
  addTearDown(account.close);
  final shelf = FakeShelfRepository();
  addTearDown(shelf.close);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ByMediaKind<ShelfRepository>>.value(
          value: shelves ?? onlyMovies(shelf),
        ),
        Provider<MovieListsRepository>.value(value: FakeMovieListsRepository()),
        Provider<AuthRepository>.value(value: account),
        ChangeNotifierProvider(
          create: (_) => SessionNotifier(repository: account),
        ),
        ChangeNotifierProvider(
          create: (_) => CrashReportingConsentNotifier(
            repository: FakeCrashReportingRepository(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              MyStreamingsNotifier(repository: FakeMyStreamingsRepository()),
        ),
      ],
      child: testRouterApp(
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Liga o "Meus streamings" pela primeira vez, só com a Netflix.
Future<void> chooseNetflix(WidgetTester tester) async {
  await tester.tap(find.text('Meus streamings'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Netflix'));
  await tester.pump();
  await tester.tap(find.text('Pronto'));
  await tester.pumpAndSettle();
}

/// O pôster do filme 1: o da grade lê o título, e o do cabeçalho dos
/// Detalhes, que pousa no fim do voo, lê "Pôster de…".
bool isFirstMovie(MoviePoster poster) => {
  'Filme 1',
  lookupAppLocalizations(AppLocale.locale).detailsPosterOf('Filme 1'),
}.contains(poster.label);

Future<void> tapDestination(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// O `Scaffold` da tela de Descobrir, que só mantém o mesmo `State` se a aba
/// não for reconstruída do zero.
ScaffoldState discoverScaffoldState(WidgetTester tester) => tester.state(
  find
      .ancestor(
        of: find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Descobrir'),
        ),
        matching: find.byType(Scaffold),
      )
      .first,
);

Rect _globalRect(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

bool _contains(Rect outer, Rect inner) =>
    inner.left >= outer.left &&
    inner.top >= outer.top &&
    inner.right <= outer.right &&
    inner.bottom <= outer.bottom;

void main() {
  group('shell de navegação', () {
    testWidgets('deve abrir na aba Descobrir', (tester) async {
      final router = await pumpAppRouter(tester);

      expect(router.state.matchedLocation, AppRoutes.discover);
    });

    testWidgets('a aba Descobrir deve carregar a primeira categoria', (
      tester,
    ) async {
      await pumpAppRouter(tester);

      // O stub responde lista vazia: ver o vazio prova que o load() rodou.
      expect(
        find.descendant(
          of: find.byType(DiscoverScreen),
          matching: find.text('Nenhum filme por aqui agora.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('deve mostrar a barra com as 4 abas em PT-BR', (tester) async {
      await pumpAppRouter(tester);

      final labels = tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((destination) => destination.label);
      expect(labels, ['Descobrir', 'Buscar', 'Estante', 'Perfil']);
    });
  });

  group('rota desconhecida', () {
    testWidgets('deve mostrar que a página não foi encontrada', (tester) async {
      final router = await pumpAppRouter(tester);

      router.go('/nao-existe');
      await tester.pumpAndSettle();

      expect(find.text('Página não encontrada'), findsOneWidget);
    });

    testWidgets('deve voltar para Descobrir pela ação da tela', (tester) async {
      final router = await pumpAppRouter(tester);
      router.go('/nao-existe');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ir para Descobrir'));
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, AppRoutes.discover);
    });
  });

  group('aba Buscar', () {
    testWidgets('deve mostrar a tela de busca', (tester) async {
      await pumpAppRouter(tester);

      await tapDestination(tester, 'Buscar');

      expect(find.byType(SearchScreen), findsOneWidget);
    });

    testWidgets('deve guardar o termo ao trocar de aba e voltar', (
      tester,
    ) async {
      await pumpAppRouter(tester);
      await tapDestination(tester, 'Buscar');
      await tester.enterText(find.byType(TextField), 'matrix');
      await tester.pumpAndSettle();

      await tapDestination(tester, 'Descobrir');
      await tapDestination(tester, 'Buscar');

      expect(
        find.descendant(
          of: find.byType(SearchScreen),
          matching: find.text('matrix'),
        ),
        findsOneWidget,
      );
    });
  });

  group('pilha por aba', () {
    testWidgets('deve manter o estado da aba ao trocar e voltar', (
      tester,
    ) async {
      await pumpAppRouter(tester);
      final before = discoverScaffoldState(tester);

      await tapDestination(tester, 'Buscar');
      await tapDestination(tester, 'Descobrir');

      expect(discoverScaffoldState(tester), same(before));
    });
  });

  group('Estante', () {
    testWidgets('deve mostrar a Estante na aba Estante', (tester) async {
      await pumpAppRouter(tester);

      await tapDestination(tester, 'Estante');

      expect(find.byType(ShelfScreen), findsOneWidget);
    });

    testWidgets('deve abrir os Detalhes dentro da aba Estante', (tester) async {
      final router = await pumpAppRouter(tester);

      router.go(AppRoutes.movieDetails(AppRoutes.shelf, 550));
      await tester.pumpAndSettle();

      expect(find.byType(MovieDetailsScreen), findsOneWidget);
    });

    testWidgets('deve abrir uma lista dentro da aba Estante', (tester) async {
      final router = await pumpAppRouter(tester);

      router.go(AppRoutes.shelfList('Lst0aBcDeFgHiJkLmNoP'));
      await tester.pumpAndSettle();

      expect(find.byType(MovieListScreen), findsOneWidget);
    });

    testWidgets('deve abrir os Detalhes dentro de uma lista', (tester) async {
      final router = await pumpAppRouter(tester);

      router.go(
        AppRoutes.movieDetails(
          AppRoutes.shelfList('Lst0aBcDeFgHiJkLmNoP'),
          550,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MovieDetailsScreen), findsOneWidget);
    });
  });

  group('troca de aba', () {
    for (final (label, from, to) in [
      ('Descobrir', AppRoutes.profile, AppRoutes.discover),
      ('Buscar', AppRoutes.discover, AppRoutes.search),
      ('Estante', AppRoutes.discover, AppRoutes.shelf),
      ('Perfil', AppRoutes.discover, AppRoutes.profile),
    ]) {
      testWidgets('deve ir de $from para $to ao tocar em $label', (
        tester,
      ) async {
        final router = await pumpAppRouter(tester);
        router.go(from);
        await tester.pumpAndSettle();

        await tapDestination(tester, label);

        expect(router.state.matchedLocation, to);
      });
    }

    testWidgets('deve marcar o destino tocado como selecionado', (
      tester,
    ) async {
      await pumpAppRouter(tester);

      await tapDestination(tester, 'Estante');

      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 2);
    });

    // A Estante é a única aba cujo título difere do rótulo da barra.
    for (final (label, title) in [
      ('Descobrir', 'Descobrir'),
      ('Buscar', 'Buscar'),
      ('Estante', 'Minha estante'),
      ('Perfil', 'Perfil'),
    ]) {
      testWidgets('deve mostrar $title na app bar ao tocar em $label', (
        tester,
      ) async {
        await pumpAppRouter(tester);

        await tapDestination(tester, label);

        expect(
          find.descendant(of: find.byType(AppBar), matching: find.text(title)),
          findsOneWidget,
        );
      });
    }
  });

  group('acessibilidade', () {
    // Os guidelines passam até com rótulo vazio, porque o Material já põe
    // "Guia N de 4" na semântica; por isso o nome de cada aba é conferido aqui.
    for (final label in ['Descobrir', 'Buscar', 'Estante', 'Perfil']) {
      testWidgets('deve anunciar a aba $label ao leitor de tela', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpAppRouter(tester);

        expect(find.bySemanticsLabel(RegExp('^$label\n')), findsOneWidget);
        semantics.dispose();
      });
    }

    testWidgets('deve ter alvos de toque de 48dp na barra', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpAppRouter(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('deve ter rótulo em todo alvo de toque', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpAppRouter(tester);

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('deve ter contraste AA nos textos', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpAppRouter(tester);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    // O `NavigationBar` limita os rótulos a 1.3x, mas o texto quebra em
    // linhas e vaza da barra sem gerar erro de overflow; por isso a checagem
    // é pela posição de cada rótulo e ícone.
    for (final width in [320.0, 411.0]) {
      testWidgets('deve caber na barra com fonte 1.5x em ${width.toInt()}dp', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await pumpAppRouter(tester, textScaler: const TextScaler.linear(1.5));

        final bar = tester.getRect(find.byType(NavigationBar));
        final contents = find.descendant(
          of: find.byType(NavigationDestination),
          matching: find.byWidgetPredicate((w) => w is Text || w is Icon),
        );
        final outside = contents
            .evaluate()
            .map((element) => _globalRect(element.renderObject! as RenderBox))
            .where((rect) => !_contains(bar, rect));
        expect(outside, isEmpty);
      });
    }
  });

  group('botão voltar', () {
    for (final label in ['Buscar', 'Estante', 'Perfil']) {
      // Com predictive back, o Android fecha o app sem chamar o Flutter se o
      // último aviso disser que o app não trata o voltar.
      testWidgets('deve avisar o Android que trata o voltar em $label', (
        tester,
      ) async {
        final frameworkHandlesBack = recordFrameworkHandlesBack(tester);
        await pumpAppRouter(tester);

        await tapDestination(tester, label);

        expect(frameworkHandlesBack(), isTrue);
      });

      testWidgets('deve levar a Descobrir ao voltar em $label', (tester) async {
        final router = await pumpAppRouter(tester);
        await tapDestination(tester, label);

        await router.routerDelegate.popRoute();
        await tester.pumpAndSettle();

        expect(router.state.matchedLocation, AppRoutes.discover);
      });
    }
  });

  group('tela Sobre', () {
    final l10n = lookupAppLocalizations(AppLocale.locale);

    int selectedTab(WidgetTester tester) =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

    Future<GoRouter> openAbout(WidgetTester tester) async {
      final router = await pumpAppRouter(tester);
      router.go(AppRoutes.about);
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('deve abrir o Sobre dentro da aba Perfil', (tester) async {
      await openAbout(tester);

      expect(
        (find.byType(AboutScreen).evaluate().length, selectedTab(tester)),
        (1, 3),
      );
    });

    testWidgets('deve abrir o Sobre ao tocar na entrada do Perfil', (
      tester,
    ) async {
      await pumpAppRouter(tester);
      await tapDestination(tester, 'Perfil');

      await tester.tap(find.text(l10n.profileAboutEntry));
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsOneWidget);
    });

    testWidgets('deve mostrar no Sobre a versão do build', (tester) async {
      final router = await pumpAppRouter(tester, appVersion: '9.9.9');

      router.go(AppRoutes.about);
      await tester.pumpAndSettle();

      expect(find.text(l10n.aboutVersion('9.9.9')), findsOneWidget);
    });

    testWidgets('deve voltar ao Perfil ao voltar do Sobre', (tester) async {
      final router = await openAbout(tester);

      await router.routerDelegate.popRoute();
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, AppRoutes.profile);
    });

    testWidgets('deve avisar o Android que trata o voltar no Sobre', (
      tester,
    ) async {
      final frameworkHandlesBack = recordFrameworkHandlesBack(tester);

      await openAbout(tester);

      expect(frameworkHandlesBack(), isTrue);
    });

    testWidgets('deve animar a entrada do Sobre', (tester) async {
      await pumpAppRouter(tester);
      await tapDestination(tester, 'Perfil');

      await tester.tap(find.text(l10n.profileAboutEntry));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final route = ModalRoute.of(tester.element(find.byType(AboutScreen)))!;
      expect(route.animation!.value, lessThan(1));
    });
  });

  group('detalhes do filme', () {
    final l10n = lookupAppLocalizations(AppLocale.locale);

    Future<GoRouter> openDetails(WidgetTester tester, String location) async {
      final router = await pumpAppRouter(tester);
      router.go(location);
      await tester.pumpAndSettle();
      return router;
    }

    int selectedTab(WidgetTester tester) =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

    for (final (tab, path, index) in [
      ('Descobrir', AppRoutes.discover, 0),
      ('Buscar', AppRoutes.search, 1),
    ]) {
      testWidgets('deve abrir os detalhes dentro da aba $tab', (tester) async {
        await openDetails(tester, AppRoutes.movieDetails(path, 7));

        expect(
          (
            find.byType(MovieDetailsScreen).evaluate().length,
            selectedTab(tester),
          ),
          (1, index),
        );
      });

      testWidgets('deve voltar à grade da aba $tab ao voltar', (tester) async {
        final router = await openDetails(
          tester,
          AppRoutes.movieDetails(path, 7),
        );

        await router.routerDelegate.popRoute();
        await tester.pumpAndSettle();

        expect(router.state.matchedLocation, path);
      });

      testWidgets('deve avisar o Android que trata o voltar nos detalhes '
          'da aba $tab', (tester) async {
        final frameworkHandlesBack = recordFrameworkHandlesBack(tester);

        await openDetails(tester, AppRoutes.movieDetails(path, 7));

        expect(frameworkHandlesBack(), isTrue);
      });
    }

    testWidgets('deve pedir os detalhes do id da rota', (tester) async {
      await openDetails(tester, AppRoutes.movieDetails(AppRoutes.search, 42));

      expect(find.text('Filme 42'), findsWidgets);
    });

    for (final id in [
      'abc',
      '0',
      '-1',
      '7.5',
      '99999999999999999999',
      '0x1F',
      '+7',
      ' 7',
    ]) {
      testWidgets('deve mostrar não encontrado com o id $id', (tester) async {
        await openDetails(tester, '${AppRoutes.discover}/filme/$id');

        expect(find.text(l10n.movieNotFound), findsOneWidget);
      });
    }

    // O go_router reaproveita a página quando só o parâmetro muda: o
    // provider precisa trocar junto com o id.
    testWidgets('deve trocar de filme quando só o id da rota muda', (
      tester,
    ) async {
      final router = await openDetails(
        tester,
        AppRoutes.movieDetails(AppRoutes.discover, 1),
      );

      router.go(AppRoutes.movieDetails(AppRoutes.discover, 2));
      await tester.pumpAndSettle();

      expect(find.text('Filme 2'), findsWidgets);
    });

    testWidgets('a seta da barra deve voltar à grade', (tester) async {
      final router = await openDetails(
        tester,
        AppRoutes.movieDetails(AppRoutes.search, 7),
      );

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, AppRoutes.search);
    });
  });

  group('detalhes da série', () {
    final l10n = lookupAppLocalizations(AppLocale.locale);
    final series = [
      for (var i = 1; i <= 40; i++) Series(id: i, name: 'Série $i'),
    ];

    Future<GoRouter> openSeriesTab(WidgetTester tester) async {
      final router = await pumpAppRouter(tester, series: series);
      await tester.tap(find.text(l10n.mediaKindSeries));
      await tester.pumpAndSettle();
      return router;
    }

    Series? previewOf(WidgetTester tester) => tester
        .widget<SeriesDetailsScreen>(find.byType(SeriesDetailsScreen))
        .preview;

    testWidgets('deve abrir a série tocada no Descobrir', (tester) async {
      final router = await openSeriesTab(tester);

      await tester.tap(find.byType(SeriesPoster).at(1));
      await tester.pumpAndSettle();

      expect(
        router.state.matchedLocation,
        AppRoutes.seriesDetails(AppRoutes.discover, 2),
      );
    });

    testWidgets('deve levar a série tocada aos detalhes', (tester) async {
      await openSeriesTab(tester);

      await tester.tap(find.byType(SeriesPoster).at(1));
      await tester.pumpAndSettle();

      expect(previewOf(tester), series[1]);
    });

    group('na Buscar', () {
      Future<GoRouter> searchSeries(WidgetTester tester) async {
        final router = await pumpAppRouter(tester, series: series);
        await tapDestination(tester, 'Buscar');
        await tester.enterText(find.byType(TextField), 'série');
        await tester.tap(find.text(l10n.mediaKindSeries));
        await tester.pumpAndSettle();
        return router;
      }

      testWidgets('deve abrir a série tocada dentro da aba', (tester) async {
        final router = await searchSeries(tester);

        await tester.tap(find.byType(SeriesPoster).at(1));
        await tester.pumpAndSettle();

        expect(
          (router.state.matchedLocation, previewOf(tester)),
          (AppRoutes.seriesDetails(AppRoutes.search, 2), series[1]),
        );
      });

      testWidgets('deve voltar aos resultados na mesma rolagem', (
        tester,
      ) async {
        final router = await searchSeries(tester);
        double offset() => tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              ),
            )
            .position
            .pixels;
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
        await tester.pumpAndSettle();
        final before = offset();

        await tester.tap(find.byType(SeriesPoster).first);
        await tester.pumpAndSettle();
        await router.routerDelegate.popRoute();
        await tester.pumpAndSettle();

        expect((before > 0, offset()), (true, before));
      });
    });

    testWidgets('deve ignorar uma série de outro id no extra', (tester) async {
      final router = await pumpAppRouter(tester);

      router.go(
        AppRoutes.seriesDetails(AppRoutes.discover, 2),
        extra: const Series(id: 99, name: 'Outra'),
      );
      await tester.pumpAndSettle();

      expect(previewOf(tester), isNull);
    });

    testWidgets('deve abrir os detalhes da série na Estante', (tester) async {
      final router = await pumpAppRouter(tester);

      router.go(AppRoutes.seriesDetails(AppRoutes.shelf, 2));
      await tester.pumpAndSettle();

      expect(find.byType(SeriesDetailsScreen), findsOneWidget);
    });

    testWidgets('a Estante deve renovar cada cópia na fonte do tipo dela', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester);

      router.go(AppRoutes.shelf);
      await tester.pumpAndSettle();

      final sources = tester
          .element(find.byType(ShelfScreen))
          .read<ByMediaKind<TitleCopySource>>();
      expect(
        [sources.movies, sources.series],
        [isA<TmdbMovieCopySource>(), isA<TmdbSeriesCopySource>()],
      );
    });

    testWidgets('deve pôr o pôster da grade no Hero da série', (tester) async {
      await openSeriesTab(tester);

      expect(
        tester
            .widget<Hero>(
              find
                  .ancestor(
                    of: find.byType(SeriesPoster).first,
                    matching: find.byType(Hero),
                  )
                  .first,
            )
            .tag,
        'series-poster-1',
      );
    });

    for (final id in ['abc', '0', '0x1F']) {
      testWidgets('deve mostrar não encontrada com o id $id', (tester) async {
        final router = await pumpAppRouter(tester);

        router.go('${AppRoutes.discover}/serie/$id');
        await tester.pumpAndSettle();

        expect(find.text(l10n.seriesNotFound), findsOneWidget);
      });
    }

    testWidgets('deve trocar de série quando só o id da rota muda', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester);
      router.go(AppRoutes.seriesDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();

      router.go(AppRoutes.seriesDetails(AppRoutes.discover, 2));
      await tester.pumpAndSettle();

      expect(find.text('Série 2'), findsWidgets);
    });

    testWidgets('deve voltar às séries na mesma rolagem', (tester) async {
      final router = await openSeriesTab(tester);
      double offset() => tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            ),
          )
          .position
          .pixels;
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      final before = offset();

      await tester.tap(find.byType(SeriesPoster).first);
      await tester.pumpAndSettle();
      await router.routerDelegate.popRoute();
      await tester.pumpAndSettle();

      expect((before > 0, offset()), (true, before));
    });
  });

  group('pôster da grade', () {
    final movies = [
      for (var i = 1; i <= 40; i++) Movie(id: i, title: 'Filme $i'),
    ];

    testWidgets('deve abrir os detalhes do filme tocado na Descobrir', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester, movies: movies);

      await tester.tap(find.byType(MoviePoster).at(1));
      await tester.pumpAndSettle();

      expect(
        router.state.matchedLocation,
        AppRoutes.movieDetails(AppRoutes.discover, 2),
      );
    });

    testWidgets('deve abrir os detalhes do filme tocado na Buscar', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester, movies: movies);
      await tapDestination(tester, 'Buscar');
      await tester.enterText(find.byType(TextField), 'filme');
      await tester.pump(SearchNotifier.debounce);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(MoviePoster).first);
      await tester.pumpAndSettle();

      expect(
        router.state.matchedLocation,
        AppRoutes.movieDetails(AppRoutes.search, 1),
      );
    });

    Movie? previewOf(WidgetTester tester) => tester
        .widget<MovieDetailsScreen>(find.byType(MovieDetailsScreen))
        .preview;

    testWidgets('deve levar o filme tocado na Descobrir aos detalhes', (
      tester,
    ) async {
      await pumpAppRouter(tester, movies: movies);

      await tester.tap(find.byType(MoviePoster).at(1));
      await tester.pumpAndSettle();

      expect(previewOf(tester), movies[1]);
    });

    testWidgets('deve levar o filme tocado na Buscar aos detalhes', (
      tester,
    ) async {
      await pumpAppRouter(tester, movies: movies);
      await tapDestination(tester, 'Buscar');
      await tester.enterText(find.byType(TextField), 'filme');
      await tester.pump(SearchNotifier.debounce);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(MoviePoster).first);
      await tester.pumpAndSettle();

      expect(previewOf(tester), movies[0]);
    });

    testWidgets('deve vir sem filme da grade quando a URL abre os detalhes', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester, movies: movies);

      router.go(AppRoutes.movieDetails(AppRoutes.discover, 2));
      await tester.pumpAndSettle();

      expect(previewOf(tester), isNull);
    });

    testWidgets('deve animar a entrada dos detalhes', (tester) async {
      await pumpAppRouter(tester, movies: movies);

      await tester.tap(find.byType(MoviePoster).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final route = ModalRoute.of(
        tester.element(find.byType(MovieDetailsScreen)),
      )!;
      expect(route.animation!.value, lessThan(1));
    });

    testWidgets('deve voar com o pôster da grade até os detalhes', (
      tester,
    ) async {
      await pumpAppRouter(tester, movies: movies);
      final grid = tester.getSize(find.byType(MoviePoster).first).width;

      await tester.tap(find.byType(MoviePoster).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // A grade continua visível embaixo durante a transição: só o pôster do
      // filme tocado interessa, e o da grade fica escondido pelo Hero.
      expect(
        tester
            .getSize(
              find.byWidgetPredicate(
                (widget) => widget is MoviePoster && isFirstMovie(widget),
              ),
            )
            .width,
        // A célula pode ser mais larga ou mais estreita que o cabeçalho,
        // conforme a tela do teste: o voo fica entre os dois.
        inExclusiveRange(
          math.min(grid, AppSizes.detailsPosterWidth),
          math.max(grid, AppSizes.detailsPosterWidth),
        ),
      );
    });

    testWidgets('deve manter a proporção do pôster quando o teclado fecha no '
        'meio do voo', (tester) async {
      await pumpAppRouter(tester, movies: movies);
      await tapDestination(tester, 'Buscar');
      await tester.enterText(find.byType(TextField), 'filme');
      await tester.pump(SearchNotifier.debounce);
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(MoviePoster).first);
      await tester.pump();
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pump(const Duration(milliseconds: 100));

      final size = tester.getSize(
        find.byWidgetPredicate(
          (widget) => widget is MoviePoster && isFirstMovie(widget),
        ),
      );
      expect(size.width / size.height, closeTo(2 / 3, 0.01));
    });

    testWidgets('deve ignorar um filme de outro id no extra', (tester) async {
      final router = await pumpAppRouter(tester, movies: movies);

      router.go(
        AppRoutes.movieDetails(AppRoutes.discover, 2),
        extra: const Movie(id: 99, title: 'Outro'),
      );
      await tester.pumpAndSettle();

      expect(previewOf(tester), isNull);
    });

    testWidgets('deve voltar à grade na mesma rolagem', (tester) async {
      final router = await pumpAppRouter(tester, movies: movies);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      final offset = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;

      await tester.tap(find.byType(MoviePoster).first);
      await tester.pumpAndSettle();
      await router.routerDelegate.popRoute();
      await tester.pumpAndSettle();

      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels,
        offset,
      );
    });
  });

  group('recomendados', () {
    const movies = [
      Movie(id: 1, title: 'Filme 1'),
      Movie(id: 2, title: 'Filme 2'),
    ];
    const series = [
      Series(id: 1, name: 'Série 1'),
      Series(id: 2, name: 'Série 2'),
    ];

    String? openTitle(WidgetTester tester) => tester
        .widget<Text>(
          find.descendant(of: find.byType(AppBar), matching: find.byType(Text)),
        )
        .data;

    Future<void> tapRecommended(WidgetTester tester, String title) async {
      final card = find.widgetWithText(RecommendedCard, title);
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
    }

    Future<void> goBack(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    for (final (origin, path) in [
      ('da Descobrir', AppRoutes.discover),
      ('da Buscar', AppRoutes.search),
      ('da Estante', AppRoutes.shelf),
      ('de uma lista', AppRoutes.shelfList('Lst0aBcDeFgHiJkLmNoP')),
    ]) {
      testWidgets('deve abrir o filme tocado nos Detalhes $origin', (
        tester,
      ) async {
        final router = await pumpAppRouter(tester, recommendedMovies: movies);
        router.go(AppRoutes.movieDetails(path, 1));
        await tester.pumpAndSettle();

        await tapRecommended(tester, 'Filme 2');

        expect(
          (openTitle(tester), router.state.matchedLocation),
          ('Filme 2', AppRoutes.movieDetails(path, 2)),
        );
      });

      testWidgets('o voltar deve devolver o filme anterior $origin', (
        tester,
      ) async {
        final router = await pumpAppRouter(tester, recommendedMovies: movies);
        router.go(AppRoutes.movieDetails(path, 1));
        await tester.pumpAndSettle();
        await tapRecommended(tester, 'Filme 2');

        await goBack(tester);

        expect(openTitle(tester), 'Filme 1');
      });
    }

    testWidgets('deve abrir o filme tocado na saga, e o voltar deve devolver '
        'o anterior', (tester) async {
      final router = await pumpAppRouter(tester, sagaMovies: movies);
      router.go(AppRoutes.movieDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Filme 2'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Filme 2'));
      await tester.pumpAndSettle();
      final opened = openTitle(tester);
      await goBack(tester);

      expect((opened, openTitle(tester)), ('Filme 2', 'Filme 1'));
    });

    testWidgets('deve levar o filme tocado, para o pôster aparecer antes dos '
        'detalhes', (tester) async {
      final router = await pumpAppRouter(tester, recommendedMovies: movies);
      router.go(AppRoutes.movieDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();

      await tapRecommended(tester, 'Filme 2');

      expect(
        tester
            .widget<MovieDetailsScreen>(find.byType(MovieDetailsScreen))
            .preview,
        movies[1],
      );
    });

    testWidgets('deve levar a série tocada, para o pôster aparecer antes dos '
        'detalhes', (tester) async {
      final router = await pumpAppRouter(tester, recommendedSeries: series);
      router.go(AppRoutes.seriesDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();

      await tapRecommended(tester, 'Série 2');

      expect(
        tester
            .widget<SeriesDetailsScreen>(find.byType(SeriesDetailsScreen))
            .preview,
        series[1],
      );
    });

    testWidgets('o voltar deve devolver a série anterior', (tester) async {
      final router = await pumpAppRouter(tester, recommendedSeries: series);
      router.go(AppRoutes.seriesDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();
      await tapRecommended(tester, 'Série 2');
      final opened = openTitle(tester);

      await goBack(tester);

      expect((opened, openTitle(tester)), ('Série 2', 'Série 1'));
    });

    testWidgets('deve desfazer passo a passo a volta ao mesmo filme', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester, recommendedMovies: movies);
      router.go(AppRoutes.movieDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();
      await tapRecommended(tester, 'Filme 2');
      await tapRecommended(tester, 'Filme 1');

      final titles = [openTitle(tester)];
      for (var i = 0; i < 2; i++) {
        await goBack(tester);
        titles.add(openTitle(tester));
      }

      expect(titles, ['Filme 1', 'Filme 2', 'Filme 1']);
    });

    testWidgets('dois toques rápidos devem abrir uma tela só', (tester) async {
      final router = await pumpAppRouter(tester, recommendedMovies: movies);
      router.go(AppRoutes.movieDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();
      final card = find.widgetWithText(RecommendedCard, 'Filme 2');
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      final position = tester.getCenter(card);

      await tester.tapAt(position);
      await tester.tapAt(position);
      await tester.pumpAndSettle();
      await goBack(tester);

      expect(openTitle(tester), 'Filme 1');
    });

    testWidgets('deve manter a pilha ao trocar de aba e voltar', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester, recommendedMovies: movies);
      router.go(AppRoutes.movieDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();
      await tapRecommended(tester, 'Filme 2');

      await tapDestination(tester, 'Buscar');
      await tapDestination(tester, 'Descobrir');
      final kept = openTitle(tester);
      await goBack(tester);

      expect((kept, openTitle(tester)), ('Filme 2', 'Filme 1'));
    });

    testWidgets('tocar na aba aberta deve voltar para a raiz dela', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester, recommendedMovies: movies);
      router.go(AppRoutes.movieDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();
      await tapRecommended(tester, 'Filme 2');

      await tapDestination(tester, 'Descobrir');

      expect(find.byType(MovieDetailsScreen), findsNothing);
    });
  });

  group('pessoa do elenco', () {
    const cast = [CastMember(id: 5, name: 'Sônia Braga', character: 'Clara')];

    String? openTitle(WidgetTester tester) => tester
        .widget<Text>(
          find.descendant(of: find.byType(AppBar), matching: find.byType(Text)),
        )
        .data;

    Future<void> tapVisible(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    for (final (origin, path) in [
      ('da Descobrir', AppRoutes.discover),
      ('da Buscar', AppRoutes.search),
      ('da Estante', AppRoutes.shelf),
      ('de uma lista', AppRoutes.shelfList('Lst0aBcDeFgHiJkLmNoP')),
    ]) {
      testWidgets('deve ir do filme à pessoa, à série dela e voltar passo a '
          'passo $origin', (tester) async {
        final router = await pumpAppRouter(
          tester,
          cast: cast,
          series: const [Series(id: 3, name: 'Série 3')],
        );
        router.go(AppRoutes.movieDetails(path, 1));
        await tester.pumpAndSettle();

        await tapVisible(tester, find.byType(CastMemberCard));
        final titles = [openTitle(tester)];
        await tapVisible(
          tester,
          find.descendant(
            of: find.byType(PersonScreen),
            matching: find.byType(SeriesPoster),
          ),
        );
        titles.add(openTitle(tester));
        for (var i = 0; i < 2; i++) {
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          titles.add(openTitle(tester));
        }

        expect(titles, ['Pessoa 5', 'Série 3', 'Pessoa 5', 'Filme 1']);
      });
    }

    testWidgets('deve abrir a pessoa do elenco da série', (tester) async {
      final router = await pumpAppRouter(tester, cast: cast);
      router.go(AppRoutes.seriesDetails(AppRoutes.discover, 1));
      await tester.pumpAndSettle();

      await tapVisible(tester, find.byType(CastMemberCard));

      expect(
        router.state.matchedLocation,
        AppRoutes.person(AppRoutes.discover, 5),
      );
    });

    testWidgets('deve abrir o filme tocado na página da pessoa', (
      tester,
    ) async {
      const movie = Movie(id: 2, title: 'Filme 2');
      final router = await pumpAppRouter(tester, movies: const [movie]);
      router.go(AppRoutes.person(AppRoutes.search, 5));
      await tester.pumpAndSettle();

      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(PersonScreen),
          matching: find.byType(MoviePoster),
        ),
      );

      expect(
        tester
            .widget<MovieDetailsScreen>(find.byType(MovieDetailsScreen))
            .preview,
        movie,
      );
    });

    testWidgets('deve mostrar não encontrada com o id inválido', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester);
      router.go('${AppRoutes.discover}/pessoa/abc');
      await tester.pumpAndSettle();

      expect(find.text('Pessoa não encontrada.'), findsOneWidget);
    });
  });

  group('temporada', () {
    for (final (origin, path) in [
      ('da Descobrir', AppRoutes.discover),
      ('da Buscar', AppRoutes.search),
      ('da Estante', AppRoutes.shelf),
      ('de uma lista', AppRoutes.shelfList('Lst0aBcDeFgHiJkLmNoP')),
    ]) {
      testWidgets('deve abrir a temporada tocada e voltar à série $origin', (
        tester,
      ) async {
        final router = await pumpAppRouter(
          tester,
          seasons: const [
            SeasonSummary(number: 2, name: 'Temporada 2', episodeCount: 8),
          ],
        );
        router.go(AppRoutes.seriesDetails(path, 7));
        await tester.pumpAndSettle();
        final card = find.text('Temporada 2');
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();

        await tester.tap(card);
        await tester.pumpAndSettle();
        final opened = router.state.matchedLocation;
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        expect(
          (opened, router.state.matchedLocation),
          (AppRoutes.season(path, 7, 2), AppRoutes.seriesDetails(path, 7)),
        );
      });
    }

    testWidgets('deve mostrar não encontrada com o número inválido', (
      tester,
    ) async {
      final router = await pumpAppRouter(tester);
      router.go('${AppRoutes.discover}/serie/7/temporada/abc');
      await tester.pumpAndSettle();

      expect(find.text('Temporada não encontrada.'), findsOneWidget);
    });
  });

  group('gêneros', () {
    testWidgets('deve ir do gênero ao filme e voltar passo a passo', (
      tester,
    ) async {
      final router = await pumpAppRouter(
        tester,
        movies: const [Movie(id: 2, title: 'Filme 2')],
      );
      await tapDestination(tester, 'Buscar');
      await tester.ensureVisible(find.text('Aventura'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Aventura'));
      await tester.pumpAndSettle();
      final locations = [router.state.matchedLocation];
      await tester.tap(find.byType(MoviePoster));
      await tester.pumpAndSettle();
      locations.add(router.state.matchedLocation);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        locations.add(router.state.matchedLocation);
      }

      final genre = AppRoutes.movieGenre(MovieGenre.adventure.name);
      expect(locations, [
        genre,
        AppRoutes.movieDetails(AppRoutes.search, 2),
        genre,
        AppRoutes.search,
      ]);
    });

    testWidgets('deve abrir a série tocada no gênero', (tester) async {
      final router = await pumpAppRouter(
        tester,
        series: const [Series(id: 3, name: 'Série 3')],
      );
      router.go(AppRoutes.seriesGenre(SeriesGenre.soap.name));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(SeriesPoster));
      await tester.pumpAndSettle();

      expect(
        router.state.matchedLocation,
        AppRoutes.seriesDetails(AppRoutes.search, 3),
      );
    });

    final l10n = lookupAppLocalizations(AppLocale.locale);
    for (final (kind, screen) in [
      (MediaKind.movies, ExploreMoviesScreen),
      (MediaKind.series, ExploreSeriesScreen),
    ]) {
      testWidgets('"Todos os gêneros" deve abrir a grade de $kind', (
        tester,
      ) async {
        final router = await pumpAppRouter(tester);
        router.go(AppRoutes.search);
        await tester.pumpAndSettle();
        if (kind == MediaKind.series) {
          await tester.tap(find.text(l10n.mediaKindSeries).hitTestable());
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text(l10n.genresAll));
        await tester.pumpAndSettle();

        expect(
          [find.byType(screen), find.widgetWithText(AppBar, l10n.genresAll)],
          [findsOneWidget, findsOneWidget],
        );
      });
    }

    for (final path in [
      AppRoutes.movieGenre('nenhum'),
      AppRoutes.seriesGenre('nenhum'),
    ]) {
      testWidgets('deve ir para a Buscar com o gênero desconhecido em $path', (
        tester,
      ) async {
        final router = await pumpAppRouter(tester);
        router.go(path);
        await tester.pumpAndSettle();

        expect(router.state.matchedLocation, AppRoutes.search);
      });
    }
  });

  group('meus streamings', () {
    testWidgets('o Perfil deve abrir a escolha dos serviços', (tester) async {
      await pumpAppRouter(tester);
      await tapDestination(tester, 'Perfil');

      await tester.tap(find.text('Meus streamings'));
      await tester.pumpAndSettle();

      expect(find.byType(StreamingsScreen), findsOneWidget);
    });

    testWidgets('o chip da grade deve abrir a escolha, e o "Pronto" voltar com '
        'o filtro ligado', (tester) async {
      final router = await pumpAppRouter(tester);
      router.go(AppRoutes.allMovies);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Meus streamings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Netflix'));
      await tester.pump();
      await tester.tap(find.text('Pronto'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<FilterChip>(
              find.widgetWithText(FilterChip, 'Meus streamings'),
            )
            .selected,
        isTrue,
      );
    });

    testWidgets('trocar os serviços pela grade deve pedir uma vez só, com a '
        'escolha nova', (tester) async {
      final movies = StubMovieRepository();
      final router = await pumpAppRouter(tester, movieRepository: movies);
      router.go(AppRoutes.allMovies);
      await tester.pumpAndSettle();
      await chooseNetflix(tester);
      movies.exploredFilters.clear();

      await tester.tap(find.text('Meus streamings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Amazon Prime Video'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pronto'));
      await tester.pumpAndSettle();

      expect(
        [for (final filter in movies.exploredFilters) filter.streamings],
        [
          {8, 119},
        ],
      );
    });
  });

  testWidgets('a pessoa achada na Buscar deve abrir a página dela', (
    tester,
  ) async {
    await pumpAppRouter(
      tester,
      people: const [PersonSummary(id: 31, name: 'Tom Hanks')],
    );
    await tapDestination(tester, 'Buscar');
    await tester.enterText(find.byType(TextField), 'tom');
    await tester.pumpAndSettle(SearchNotifier.debounce);

    await tester.tap(find.text('Tom Hanks'));
    await tester.pumpAndSettle();

    expect(find.byType(PersonScreen), findsOneWidget);
  });

  group('o que ver hoje', () {
    const noShelf = ByMediaKind<ShelfRepository>(
      movies: UnavailableShelfRepository(),
      series: UnavailableShelfRepository(),
    );

    testWidgets('o botão do Descobrir deve sortear um filme', (tester) async {
      await pumpAppRouter(
        tester,
        movies: [Movie(id: 1, title: 'Filme 1', releaseDate: DateTime(2000))],
        shelves: noShelf,
      );

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver detalhes'));
      await tester.pumpAndSettle();

      expect(find.byType(MovieDetailsScreen), findsOneWidget);
    });

    testWidgets('com Séries escolhido, deve sortear uma série', (tester) async {
      await pumpAppRouter(
        tester,
        series: [Series(id: 1, name: 'Série 1', firstAirDate: DateTime(2000))],
        shelves: noShelf,
      );
      await tester.tap(find.text('Séries'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver detalhes'));
      await tester.pumpAndSettle();

      expect(find.byType(SeriesDetailsScreen), findsOneWidget);
    });

    for (final (tab, own, other) in [
      ('Filmes', 'Duração', 'Emissora'),
      ('Séries', 'Emissora', 'Duração'),
    ]) {
      testWidgets('o sorteio de $tab deve ter $own, e não $other', (
        tester,
      ) async {
        await pumpAppRouter(tester, shelves: noShelf);
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Mais filtros'));
        await tester.pumpAndSettle();

        expect(
          [find.text(own), find.text(other)],
          [findsOneWidget, findsNothing],
        );
      });
    }

    testWidgets('o sorteio das séries deve consultar a Estante das séries', (
      tester,
    ) async {
      final moviesShelf = FakeShelfRepository();
      final seriesShelf = FakeShelfRepository();
      await pumpAppRouter(
        tester,
        series: [Series(id: 1, name: 'Série 1', firstAirDate: DateTime(2000))],
        shelves: ByMediaKind(movies: moviesShelf, series: seriesShelf),
      );
      await tester.tap(find.text('Séries'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump();
      seriesShelf.emit(const NotOnShelf());
      await tester.pumpAndSettle();

      expect(
        [moviesShelf.watchedTitleIds, seriesShelf.watchedTitleIds],
        [
          isEmpty,
          [1],
        ],
      );
    });

    group('com o seletor Filmes | Séries', () {
      Future<(StubMovieRepository, StubSeriesRepository)> openDraw(
        WidgetTester tester,
      ) async {
        final movies = StubMovieRepository(
          movies: [Movie(id: 1, title: 'Filme 1', releaseDate: DateTime(2000))],
        );
        final series = StubSeriesRepository(
          series: [
            Series(id: 1, name: 'Série 1', firstAirDate: DateTime(2000)),
          ],
        );
        await pumpAppRouter(
          tester,
          movieRepository: movies,
          seriesRepository: series,
          shelves: noShelf,
        );
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        return (movies, series);
      }

      testWidgets('tocar em Séries deve sortear uma série na hora', (
        tester,
      ) async {
        await openDraw(tester);

        await tester.tap(find.text('Séries'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ver detalhes'));
        await tester.pumpAndSettle();

        expect(find.byType(SeriesDetailsScreen), findsOneWidget);
      });

      testWidgets('voltar a Filmes deve sortear um filme', (tester) async {
        await openDraw(tester);
        await tester.tap(find.text('Séries'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Filmes'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ver detalhes'));
        await tester.pumpAndSettle();

        expect(find.byType(MovieDetailsScreen), findsOneWidget);
      });

      testWidgets('a troca deve manter só "Meus streamings", num sorteio só', (
        tester,
      ) async {
        final (_, series) = await openDraw(tester);
        await chooseNetflix(tester);
        await tester.tap(find.text('País'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Brasil'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Séries'));
        await tester.pumpAndSettle();

        expect(series.exploredFilters, const [
          TitleFilter(
            rating: MinimumRating.seven,
            streamings: {8},
            knownOnly: true,
          ),
        ]);
      });

      testWidgets('"Meus streamings" desligado em Séries deve continuar '
          'desligado em Filmes', (tester) async {
        final (movies, _) = await openDraw(tester);
        await chooseNetflix(tester);
        await tester.tap(find.text('Séries'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Desligar “Meus streamings”'));
        await tester.pumpAndSettle();
        movies.exploredFilters.clear();

        await tester.tap(find.text('Filmes'));
        await tester.pumpAndSettle();

        expect(movies.exploredFilters.single.streamings, isEmpty);
      });

      testWidgets('a troca não deve tirar o foco do seletor', (tester) async {
        await openDraw(tester);
        Focus.of(tester.element(find.text('Séries'))).requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(
          Focus.of(tester.element(find.text('Séries'))).hasPrimaryFocus,
          isTrue,
        );
      });

      testWidgets('o voltar depois da troca deve sair do sorteio', (
        tester,
      ) async {
        await openDraw(tester);
        await tester.tap(find.text('Séries'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        expect(find.byType(DiscoverScreen), findsOneWidget);
      });
    });

    testWidgets('"Meus streamings" deve abrir na aba Descobrir e voltar', (
      tester,
    ) async {
      final router = await pumpAppRouter(
        tester,
        movies: [Movie(id: 1, title: 'Filme 1', releaseDate: DateTime(2000))],
        shelves: noShelf,
      );
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Meus streamings'));
      await tester.pumpAndSettle();
      final opened = router.state.matchedLocation;
      router.pop();
      await tester.pumpAndSettle();

      expect(
        [opened, router.state.matchedLocation],
        [AppRoutes.discoverStreamings, AppRoutes.drawMovie],
      );
    });

    testWidgets('voltar de "Meus streamings" sem mudar nada não deve sortear '
        'de novo', (tester) async {
      final movies = StubMovieRepository(
        movies: [Movie(id: 1, title: 'Filme 1', releaseDate: DateTime(2000))],
      );
      await pumpAppRouter(tester, movieRepository: movies, shelves: noShelf);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await chooseNetflix(tester);
      movies.exploredFilters.clear();

      await tester.tap(find.text('Meus streamings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pronto'));
      await tester.pumpAndSettle();

      expect(movies.exploredFilters, isEmpty);
    });

    testWidgets('o toque duplo em "Meus streamings" deve abrir uma tela só', (
      tester,
    ) async {
      final router = await pumpAppRouter(
        tester,
        movies: [Movie(id: 1, title: 'Filme 1', releaseDate: DateTime(2000))],
        shelves: noShelf,
      );
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await chooseNetflix(tester);

      final button = find.text('Meus streamings');
      await tester.tap(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pronto'));
      await tester.pumpAndSettle();

      expect(router.state.matchedLocation, AppRoutes.drawMovie);
    });
  });

  testWidgets('tocar num ator em alta deve abrir a página dele na Buscar', (
    tester,
  ) async {
    final router = await pumpAppRouter(
      tester,
      people: const [PersonSummary(id: 9, name: 'Fernanda Torres')],
    );
    await tester.tap(find.text('Buscar').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Fernanda Torres'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fernanda Torres'));
    await tester.pumpAndSettle();

    expect(router.state.matchedLocation, AppRoutes.person(AppRoutes.search, 9));
  });
}
