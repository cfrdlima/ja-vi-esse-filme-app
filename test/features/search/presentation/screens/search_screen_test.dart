import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/core/theme/app_motion.dart';
import 'package:ja_vi_esse_filme/core/widgets/media_kind_selector.dart';
import 'package:ja_vi_esse_filme/core/widgets/poster_skeleton.dart';
import 'package:ja_vi_esse_filme/core/widgets/state_fade_in.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_genre.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/movie_poster.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person_summary.dart';
import 'package:ja_vi_esse_filme/features/people/presentation/state/trending_people_notifier.dart';
import 'package:ja_vi_esse_filme/features/search/presentation/screens/search_screen.dart';
import 'package:ja_vi_esse_filme/features/search/presentation/state/search_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_movie_repository.dart';
import '../../../../helpers/fake_person_repository.dart';
import '../../../../helpers/fake_series_repository.dart';
import '../../../../helpers/state_entrance.dart';
import '../../../../helpers/test_app.dart';

/// Só os acentos que os nomes dos gêneros usam.
String removeDiacritics(String text) {
  const accents = {
    'á': 'a',
    'ã': 'a',
    'ç': 'c',
    'é': 'e',
    'ê': 'e',
    'í': 'i',
    'ó': 'o',
    'õ': 'o',
    'ú': 'u',
  };
  return accents.entries.fold(
    text.toLowerCase(),
    (result, accent) => result.replaceAll(accent.key, accent.value),
  );
}

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late FakeMovieRepository repository;
  late FakeSeriesRepository seriesRepository;
  late FakePersonRepository personRepository;

  setUp(() {
    repository = FakeMovieRepository();
    seriesRepository = FakeSeriesRepository();
    personRepository = FakePersonRepository();
  });

  // O provider cria e descarta o notifier com a árvore, como no app: o
  // debounce pendente é cancelado antes da checagem de timers do teste.
  Widget screen() => testApp(
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SearchNotifier(
            movieRepository: repository,
            seriesRepository: seriesRepository,
            personRepository: personRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TrendingPeopleNotifier(repository: personRepository),
        ),
      ],
      child: const SearchScreen(),
    ),
  );

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpWidget(screen());

  /// Digita e espera o debounce: a busca abre carregando.
  Future<void> typeAndWait(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(SearchNotifier.debounce);
  }

  Future<void> answer(WidgetTester tester, {int count = 2}) async {
    repository.complete(moviePage(page: 1, count: count, totalPages: 1));
    await tester.pump();
  }

  testWidgets('deve mostrar o título da tela', (tester) async {
    await pumpScreen(tester);

    expect(find.text(l10n.searchTitle), findsOneWidget);
  });

  group('campo', () {
    testWidgets('deve ter o rótulo visível', (tester) async {
      await pumpScreen(tester);

      expect(
        find.widgetWithText(TextField, l10n.searchFieldLabel),
        findsOneWidget,
      );
    });

    testWidgets('deve limitar o termo ao máximo do domínio', (tester) async {
      await pumpScreen(tester);

      await tester.enterText(
        find.byType(TextField),
        'a' * (SearchQuery.maxLength + 20),
      );

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        hasLength(SearchQuery.maxLength),
      );
    });

    testWidgets('deve contar o limite em code points, como o domínio', (
      tester,
    ) async {
      await pumpScreen(tester);

      // "e" + acento combinante: um caractere visível, dois code points.
      await tester.enterText(find.byType(TextField), 'e\u0301' * 60);

      expect(
        tester
            .widget<TextField>(find.byType(TextField))
            .controller!
            .text
            .runes
            .length,
        SearchQuery.maxLength,
      );
    });

    testWidgets('deve pedir ao teclado que não aprenda o termo', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(
        tester
            .widget<TextField>(find.byType(TextField))
            .enableIMEPersonalizedLearning,
        isFalse,
      );
    });

    testWidgets('deve usar a ação de buscar do teclado', (tester) async {
      await pumpScreen(tester);

      expect(
        tester.widget<TextField>(find.byType(TextField)).textInputAction,
        TextInputAction.search,
      );
    });

    testWidgets('deve buscar na hora pela ação do teclado', (tester) async {
      await pumpScreen(tester);
      await tester.enterText(find.byType(TextField), 'matrix');

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(repository.requestedQueries, [SearchQuery('matrix')]);
    });

    testWidgets('não deve mostrar o botão de limpar sem texto', (tester) async {
      await pumpScreen(tester);

      expect(find.byTooltip(l10n.searchClear), findsNothing);
    });

    testWidgets('deve mostrar o botão de limpar com texto', (tester) async {
      await pumpScreen(tester);

      await tester.enterText(find.byType(TextField), 'm');
      await tester.pump();

      expect(find.byTooltip(l10n.searchClear), findsOneWidget);
    });

    testWidgets('o botão de limpar deve ter alvo de pelo menos 48dp', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.enterText(find.byType(TextField), 'm');
      await tester.pump();

      final size = tester.getSize(
        find.ancestor(
          of: find.byTooltip(l10n.searchClear),
          matching: find.byType(IconButton),
        ),
      );

      expect(size.shortestSide, greaterThanOrEqualTo(48));
    });

    testWidgets('limpar deve apagar o termo', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'matrix');

      await tester.tap(find.byTooltip(l10n.searchClear));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('limpar deve voltar ao estado inicial', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'matrix');
      await answer(tester);

      await tester.tap(find.byTooltip(l10n.searchClear));
      await tester.pump();

      expect(find.text(l10n.searchIdle), findsOneWidget);
    });

    testWidgets('limpar deve pôr o foco no campo para o termo novo', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.enterText(find.byType(TextField), 'matrix');
      // Como depois de arrastar a grade, que fecha o teclado.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      await tester.tap(find.byTooltip(l10n.searchClear));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isTrue,
      );
    });
  });

  group('inicial', () {
    testWidgets('deve convidar a buscar antes de digitar', (tester) async {
      await pumpScreen(tester);

      expect(find.text(l10n.searchIdle), findsOneWidget);
    });

    testWidgets('deve oferecer os gêneros dos filmes', (tester) async {
      await pumpScreen(tester);

      expect(
        [find.byType(ActionChip), find.text(l10n.genreRomance)],
        [findsNWidgets(MovieGenre.values.length + 1), findsOneWidget],
      );
    });

    testWidgets('deve trocar para os gêneros das séries', (tester) async {
      await pumpScreen(tester);

      await tester.tap(find.text(l10n.mediaKindSeries));
      await tester.pump();

      expect(
        [find.byType(ActionChip), find.text(l10n.genreSoap)],
        [findsNWidgets(SeriesGenre.values.length + 1), findsOneWidget],
      );
    });

    testWidgets('deve mostrar os gêneros em ordem alfabética', (tester) async {
      await pumpScreen(tester);
      List<String> labels() => [
        for (final chip in tester.widgetList<ActionChip>(
          find.byType(ActionChip),
        ))
          if ((chip.label as Text).data case final label?
              when label != l10n.genresAll)
            removeDiacritics(label),
      ];
      final movies = labels();

      await tester.tap(find.text(l10n.mediaKindSeries));
      await tester.pump();
      final series = labels();

      expect(
        [movies, series],
        [
          [...movies]..sort(),
          [...series]..sort(),
        ],
      );
    });

    testWidgets('deve continuar no inicial com um termo curto', (tester) async {
      await pumpScreen(tester);

      await typeAndWait(tester, 'm');

      expect(find.text(l10n.searchIdle), findsOneWidget);
    });

    testWidgets('arrastar os gêneros deve fechar o teclado', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpScreen(tester);
      await tester.showKeyboard(find.byType(TextField));

      await tester.drag(find.text(l10n.genresTitle), const Offset(0, -100));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isFalse,
      );
    });

    testWidgets('não deve pedir nada antes do fim da espera', (tester) async {
      await pumpScreen(tester);

      await tester.enterText(find.byType(TextField), 'matrix');
      await tester.pump(const Duration(milliseconds: 399));

      expect(repository.requestedQueries, isEmpty);
    });
  });

  group('carregando', () {
    testWidgets('deve mostrar a grade de skeleton', (tester) async {
      await pumpScreen(tester);

      await typeAndWait(tester, 'matrix');

      expect(find.byType(PosterSkeleton), findsWidgets);
    });

    testWidgets('deve manter o campo editável', (tester) async {
      await pumpScreen(tester);

      await typeAndWait(tester, 'matrix');

      expect(
        tester.widget<TextField>(find.byType(TextField)).enabled,
        isNot(isFalse),
      );
    });
  });

  group('vazio', () {
    testWidgets('deve dizer que nada foi encontrado para o termo', (
      tester,
    ) async {
      await pumpScreen(tester);
      await typeAndWait(tester, '  xyzxyz ');

      await answer(tester, count: 0);

      expect(find.text(l10n.searchEmpty('xyzxyz')), findsOneWidget);
    });

    testWidgets('deve anunciar o vazio ao leitor de tela', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);
      await typeAndWait(tester, 'xyzxyz');

      await answer(tester, count: 0);

      expect(
        tester.getSemantics(find.text(l10n.searchEmpty('xyzxyz'))),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });

    testWidgets('não deve oferecer tentar de novo', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'xyzxyz');

      await answer(tester, count: 0);

      expect(find.text(l10n.retry), findsNothing);
    });
  });

  group('longo demais', () {
    // O campo já corta no máximo; o aviso é a defesa do estado, testada
    // mandando o termo direto ao notifier.
    Future<void> sendTooLong(WidgetTester tester) async {
      tester
          .element(find.byType(SearchScreen))
          .read<SearchNotifier>()
          .onQueryChanged('a' * (SearchQuery.maxLength + 1));
      await tester.pump();
    }

    testWidgets('deve avisar o máximo de caracteres', (tester) async {
      await pumpScreen(tester);

      await sendTooLong(tester);

      expect(
        find.text(l10n.searchTooLong(SearchQuery.maxLength)),
        findsOneWidget,
      );
    });

    testWidgets('deve anunciar o aviso ao leitor de tela', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);

      await sendTooLong(tester);

      expect(
        tester.getSemantics(
          find.text(l10n.searchTooLong(SearchQuery.maxLength)),
        ),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });
  });

  group('erro', () {
    testWidgets('deve anunciar o erro ao leitor de tela', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);
      await typeAndWait(tester, 'matrix');

      repository.fail(const NetworkFailure());
      await tester.pump();

      expect(
        tester.getSemantics(find.text(l10n.failureNetwork)),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });

    testWidgets('deve mostrar a mensagem e tentar de novo', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'matrix');

      repository.fail(const NetworkFailure());
      await tester.pump();

      expect(
        (
          find.text(l10n.failureNetwork).evaluate().length,
          find.text(l10n.retry).evaluate().length,
        ),
        (1, 1),
      );
    });

    testWidgets('tentar de novo deve repetir o mesmo termo', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'matrix');
      repository.fail(const NetworkFailure());
      await tester.pump();

      await tester.tap(find.text(l10n.retry));
      await tester.pump();

      expect(repository.requestedQueries, [
        SearchQuery('matrix'),
        SearchQuery('matrix'),
      ]);
    });
  });

  group('sucesso', () {
    testWidgets('deve mostrar os pôsteres encontrados', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'matrix');

      await answer(tester, count: 3);

      expect(find.byType(MoviePoster), findsNWidgets(3));
    });

    testWidgets('arrastar a grade deve fechar o teclado', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'matrix');
      await answer(tester, count: 3);

      expect(
        tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .keyboardDismissBehavior,
        ScrollViewKeyboardDismissBehavior.onDrag,
      );
    });

    testWidgets('um termo novo deve trocar os resultados', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'matrix');
      await answer(tester, count: 3);

      await typeAndWait(tester, 'matriz');

      expect(find.byType(PosterSkeleton), findsWidgets);
    });
  });

  group('transição entre estados', () {
    Finder entering(Finder content) =>
        find.ancestor(of: content, matching: find.byType(StateFadeIn));

    testWidgets('deve animar a troca do inicial para o termo longo demais', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.pump(AppMotion.medium);

      tester
          .element(find.byType(SearchScreen))
          .read<SearchNotifier>()
          .onQueryChanged('a' * (SearchQuery.maxLength + 1));
      await tester.pump();

      expect(
        entranceOpacity(
          tester,
          find.text(l10n.searchTooLong(SearchQuery.maxLength)),
        ),
        lessThan(1),
      );
    });

    testWidgets('deve entrar o inicial com transição', (tester) async {
      await pumpScreen(tester);

      expect(entering(find.text(l10n.searchIdle)), findsOneWidget);
    });

    testWidgets('deve entrar o termo longo demais com transição', (
      tester,
    ) async {
      await pumpScreen(tester);

      tester
          .element(find.byType(SearchScreen))
          .read<SearchNotifier>()
          .onQueryChanged('a' * (SearchQuery.maxLength + 1));
      await tester.pump();

      expect(
        entering(find.text(l10n.searchTooLong(SearchQuery.maxLength))),
        findsOneWidget,
      );
    });
  });

  group('fonte grande', () {
    Future<void> pumpLarge(WidgetTester tester) async {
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
          child: screen(),
        ),
      );
    }

    testWidgets('não deve vazar no estado inicial', (tester) async {
      await pumpLarge(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('não deve vazar no vazio com um termo longo', (tester) async {
      await pumpLarge(tester);
      await typeAndWait(tester, 'um título de filme bem comprido ' * 3);
      await answer(tester, count: 0);

      expect(tester.takeException(), isNull);
    });

    testWidgets('não deve vazar no erro', (tester) async {
      await pumpLarge(tester);
      await typeAndWait(tester, 'matrix');
      repository.fail(const RateLimitFailure());
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('séries', () {
    Future<void> openSeries(WidgetTester tester) async {
      await tester.tap(find.text(l10n.mediaKindSeries));
      await tester.pump();
    }

    Future<void> answerSeries(WidgetTester tester, {int count = 2}) async {
      seriesRepository.complete(
        seriesPage(page: 1, count: count, totalPages: 1),
      );
      await tester.pump();
    }

    MediaKind selected(WidgetTester tester) => tester
        .widget<MediaKindSelector>(find.byType(MediaKindSelector))
        .selected;

    testWidgets('deve abrir em filmes', (tester) async {
      await pumpScreen(tester);

      expect(selected(tester), MediaKind.movies);
    });

    testWidgets('deve pôr o seletor acima do campo', (tester) async {
      await pumpScreen(tester);

      expect(
        tester.getBottomLeft(find.byType(MediaKindSelector)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(TextField)).dy),
      );
    });

    testWidgets('o rótulo do campo não deve encostar no seletor com a fonte '
        '2x', (tester) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await pumpScreen(tester);
      // Com texto, o rótulo sobe para a borda do campo.
      await tester.enterText(find.byType(TextField), 'd');
      await tester.pump(const Duration(seconds: 1));

      expect(
        tester.getRect(find.text(l10n.searchFieldLabel)).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(SegmentedButton<MediaKind>)).bottom,
        ),
      );
    });

    testWidgets('deve marcar Séries ao tocar, mesmo sem termo', (tester) async {
      await pumpScreen(tester);

      await openSeries(tester);

      expect(selected(tester), MediaKind.series);
    });

    testWidgets('deve trocar o rótulo do campo', (tester) async {
      await pumpScreen(tester);

      await openSeries(tester);

      expect(
        find.widgetWithText(TextField, l10n.searchSeriesFieldLabel),
        findsOneWidget,
      );
    });

    testWidgets('a troca deve manter o texto e o foco do campo', (
      tester,
    ) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'dark');

      await openSeries(tester);

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(
        (field.controller!.text, field.focusNode!.hasFocus),
        ('dark', true),
      );
    });

    testWidgets('deve mostrar o skeleton enquanto busca as séries', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);
      await typeAndWait(tester, 'dark');

      await openSeries(tester);

      expect(find.bySemanticsLabel(l10n.seriesLoading), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('deve mostrar os pôsteres das séries', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'dark');
      await openSeries(tester);

      await answerSeries(tester, count: 3);

      expect(find.byType(SeriesPoster), findsNWidgets(3));
    });

    testWidgets('deve dizer que nenhuma série foi encontrada', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'xyzxyz');
      await openSeries(tester);

      await answerSeries(tester, count: 0);

      expect(find.text(l10n.searchSeriesEmpty('xyzxyz')), findsOneWidget);
    });

    testWidgets('deve tentar de novo nas séries depois do erro', (
      tester,
    ) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'dark');
      await openSeries(tester);
      seriesRepository.fail(const NetworkFailure());
      await tester.pump();

      await tester.tap(find.text(l10n.retry));
      await tester.pump();

      expect(seriesRepository.requestedQueries, [
        SearchQuery('dark'),
        SearchQuery('dark'),
      ]);
    });

    group('transição entre estados', () {
      Finder entering(Finder content) =>
          find.ancestor(of: content, matching: find.byType(StateFadeIn));

      testWidgets('deve entrar a espera do limite com transição', (
        tester,
      ) async {
        await pumpScreen(tester);
        await typeAndWait(tester, 'dark');
        repository.fail(
          const RateLimitFailure(retryAfter: Duration(seconds: 10)),
        );
        await tester.pump();

        await openSeries(tester);

        expect(entering(find.text(l10n.searchWaiting)), findsOneWidget);
      });
    });

    testWidgets('deve avisar que a busca espera o limite do TMDB', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester);
      await typeAndWait(tester, 'dark');
      repository.fail(
        const RateLimitFailure(retryAfter: Duration(seconds: 10)),
      );
      await tester.pump();

      await openSeries(tester);

      expect(
        tester.getSemantics(find.text(l10n.searchWaiting)),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });

    group('acessibilidade num celular estreito', () {
      final states = <String, Future<void> Function(WidgetTester)>{
        'no inicial': openSeries,
        'no sucesso': (tester) async {
          await typeAndWait(tester, 'dark');
          await openSeries(tester);
          await answerSeries(tester);
        },
        'no vazio com um termo longo': (tester) async {
          await typeAndWait(tester, 'um título de série bem comprido ' * 3);
          await openSeries(tester);
          await answerSeries(tester, count: 0);
        },
        'no erro': (tester) async {
          await typeAndWait(tester, 'dark');
          await openSeries(tester);
          seriesRepository.fail(const RateLimitFailure());
          await tester.pump();
        },
        'na espera do 429': (tester) async {
          await typeAndWait(tester, 'dark');
          repository.fail(
            const RateLimitFailure(retryAfter: Duration(seconds: 10)),
          );
          await tester.pump();
          await openSeries(tester);
        },
      };
      for (final MapEntry(key: state, value: reach) in states.entries) {
        for (final large in [false, true]) {
          final font = large ? ' com a fonte 2x' : '';
          testWidgets('deve ser acessível $state$font', (tester) async {
            useNarrowPhone(tester);
            if (large) useLargeFont(tester);
            await pumpScreen(tester);
            await reach(tester);
            // O contraste vale no fim da animação do seletor.
            await tester.pump(const Duration(seconds: 1));

            await expectAccessible(tester);
          });
        }
      }
    });
  });

  group('teclado aberto num celular pequeno com a fonte 2x', () {
    // 320x568 com 300 de teclado: sobra menos que o seletor e o campo juntos.
    Future<void> pumpWithKeyboard(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1
        ..viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.reset);
      useLargeFont(tester);
      await pumpScreen(tester);
      await tester.showKeyboard(find.byType(TextField));
      await tester.pumpAndSettle();
    }

    testWidgets('não deve vazar', (tester) async {
      await pumpWithKeyboard(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('deve manter o campo inteiro à vista', (tester) async {
      await pumpWithKeyboard(tester);

      final field = tester.getRect(find.byType(TextField));
      expect(
        field.top >= kToolbarHeight && field.bottom <= 568 - 300,
        isTrue,
        reason: 'campo em $field',
      );
    });
  });

  // Testes de caracterização (decisão 020): a tela já passava na auditoria.
  group('acessibilidade num celular estreito', () {
    final states = <String, Future<void> Function(WidgetTester)>{
      'no inicial': (_) async {},
      'no sucesso': (tester) async {
        await typeAndWait(tester, 'matrix');
        await answer(tester);
      },
      'no vazio com um termo longo': (tester) async {
        await typeAndWait(tester, 'um título de filme bem comprido ' * 3);
        await answer(tester, count: 0);
      },
      'no erro': (tester) async {
        await typeAndWait(tester, 'matrix');
        repository.fail(const RateLimitFailure());
        await tester.pump();
      },
      'no aviso de termo longo demais': (tester) async {
        tester
            .element(find.byType(SearchScreen))
            .read<SearchNotifier>()
            .onQueryChanged('a' * (SearchQuery.maxLength + 1));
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

  group('pessoas', () {
    const people = [
      PersonSummary(id: 31, name: 'Tom Hanks'),
      PersonSummary(
        id: 32,
        name: 'Tom Cruise Mapother Quarto de Nome Comprido',
      ),
    ];

    setUp(() => personRepository.holdSearches = true);

    Future<void> search(WidgetTester tester, {int count = 2}) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'tom');
      personRepository.completeSearch(people);
      await answer(tester, count: count);
    }

    testWidgets('deve mostrar as pessoas acima dos títulos', (tester) async {
      await search(tester);

      expect(
        tester.getBottomLeft(find.widgetWithText(ActionChip, 'Tom Hanks')).dy,
        lessThan(tester.getTopLeft(find.byType(MoviePoster).first).dy),
      );
    });

    testWidgets('sem ninguém, a faixa não deve aparecer', (tester) async {
      await pumpScreen(tester);
      await typeAndWait(tester, 'tom');
      personRepository.completeSearch(const []);
      await answer(tester);

      expect(find.text(l10n.searchPeopleTitle), findsNothing);
    });

    testWidgets('sem títulos, deve apontar para as pessoas', (tester) async {
      await search(tester, count: 0);

      expect(find.text(l10n.searchOnlyPeople), findsOneWidget);
    });

    testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await search(tester);

      await expectAccessible(tester);
    });

    testWidgets('arrastar o vazio com a faixa deve fechar o teclado', (
      tester,
    ) async {
      await search(tester, count: 0);

      await tester.drag(find.text(l10n.searchOnlyPeople), const Offset(0, -60));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isFalse,
      );
    });
  });

  group('atores em alta', () {
    const fernanda = PersonSummary(id: 9, name: 'Fernanda Torres');

    testWidgets('devem aparecer abaixo dos gêneros', (tester) async {
      personRepository.trendingAnswer = const [fernanda];
      await pumpScreen(tester);
      await tester.pump();

      expect(
        tester.getTopLeft(find.text(l10n.trendingPeopleTitle)).dy,
        greaterThan(tester.getTopLeft(find.text(l10n.genresTitle)).dy),
      );
    });

    testWidgets('sem resposta, a faixa não deve aparecer', (tester) async {
      personRepository.trendingAnswer = const NetworkFailure();
      await pumpScreen(tester);
      await tester.pump();

      expect(find.text(l10n.trendingPeopleTitle), findsNothing);
    });

    testWidgets('devem caber com a fonte 2x em 320dp', (tester) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      personRepository.trendingAnswer = const [fernanda];
      await pumpScreen(tester);
      await tester.pump();
      await tester.ensureVisible(find.text(fernanda.name));
      await tester.pumpAndSettle();

      // Sem o `expectAccessible`: ele reprova o chip de gênero que a rolagem
      // cortou na borda. Os chips da faixa já passam por ele na busca.
      expect(find.text(fernanda.name).hitTestable(), findsOneWidget);
    });
  });

  testWidgets('a barra não deve mudar de cor com a rolagem do inicial', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await pumpScreen(tester);
    Color? barColor() => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(AppBar),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;
    final before = barColor();

    await tester.drag(find.text(l10n.genresTitle), const Offset(0, -200));
    await tester.pumpAndSettle();

    expect(barColor(), before);
  });
}
