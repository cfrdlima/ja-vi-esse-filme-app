import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/age_rating.dart';
import 'package:ja_vi_esse_filme/core/details/cast_member.dart';
import 'package:ja_vi_esse_filme/core/details/cast_member_card.dart';
import 'package:ja_vi_esse_filme/core/details/recommended_card.dart';
import 'package:ja_vi_esse_filme/core/details/trailer.dart';
import 'package:ja_vi_esse_filme/core/details/trailer_list.dart';
import 'package:ja_vi_esse_filme/core/details/watch_options.dart';
import 'package:ja_vi_esse_filme/core/details/watch_section.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/links/external_link_opener.dart';
import 'package:ja_vi_esse_filme/core/media/by_media_kind.dart';
import 'package:ja_vi_esse_filme/core/theme/app_sizes.dart';
import 'package:ja_vi_esse_filme/core/widgets/poster_skeleton.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/core/widgets/state_fade_in.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/entities/auth_state.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/repositories/auth_repository.dart';
import 'package:ja_vi_esse_filme/features/auth/presentation/state/session_notifier.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_details.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/screens/movie_details_screen.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/state/movie_details_notifier.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/movie_details_content.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/movie_poster.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/poster_hero.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/shelf_repository.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/widgets/shelf_marks_bar.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_link_opener.dart';
import '../../../../helpers/fake_movie_repository.dart';
import '../../../../helpers/fake_shelf_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late FakeMovieRepository repository;
  late FakeShelfRepository shelf;
  late FakeAuthRepository auth;
  late List<Movie> tapped;

  setUp(() {
    tapped = [];
    repository = FakeMovieRepository();
    shelf = FakeShelfRepository();
    // Deslogado: as marcas ficam paradas, sem o pulso do skeleton, que não
    // deixaria o `pumpAndSettle` terminar.
    auth = FakeAuthRepository()..emit(const SignedOut());
  });

  tearDown(() async {
    shelf.close();
    await auth.close();
  });

  final complete = MovieDetails(
    id: 7,
    title: 'Duna: Parte Dois',
    overview: 'Paul Atreides se une a Chani e aos Fremen.',
    posterPath: '/poster-duna.jpg',
    releaseDate: DateTime(2024, 2, 27),
    runtime: const Duration(minutes: 166),
    voteAverage: 8.14,
    ageRating: AgeRating.from14,
    genres: ['Ficção científica', 'Aventura'],
    cast: [
      for (var i = 0; i < 15; i++)
        CastMember(
          id: i,
          name: 'Pessoa $i',
          character: 'Personagem $i',
          profilePath: i.isEven ? '/perfil-$i.jpg' : null,
        ),
    ],
    trailers: [
      Trailer(
        key: 'Way9Dexny3w',
        name: 'Trailer oficial dublado',
        kind: TrailerKind.trailer,
        official: true,
        language: 'pt',
      ),
    ],
  );

  final bare = MovieDetails(id: 7, title: 'Filme Sem Nada', overview: '');

  // Acima do `MaterialApp`, como no `main.dart`.
  Widget shelfProviders(Widget app) => MultiProvider(
    providers: [
      Provider<ByMediaKind<ShelfRepository>>.value(value: onlyMovies(shelf)),
      Provider<AuthRepository>.value(value: auth),
      ChangeNotifierProvider(create: (_) => SessionNotifier(repository: auth)),
    ],
    child: app,
  );

  Widget screen({MediaQueryData? mediaQuery, Movie? preview}) {
    final app = testApp(
      home: Provider<ExternalLinkOpener>.value(
        value: FakeLinkOpener(),
        child: ChangeNotifierProvider(
          create: (_) {
            final notifier = MovieDetailsNotifier(
              repository: repository,
              movieId: 7,
            );
            unawaited(notifier.load());
            return notifier;
          },
          child: MovieDetailsScreen(
            preview: preview,
            onMovieTap: tapped.add,
            onCastTap: (_) {},
          ),
        ),
      ),
    );
    final withShelf = shelfProviders(app);
    return mediaQuery == null
        ? withShelf
        : MediaQuery(data: mediaQuery, child: withShelf);
  }

  const preview = Movie(
    id: 7,
    title: 'Duna: Parte Dois',
    posterPath: '/poster-duna.jpg',
  );

  PosterHero heroOfPoster(WidgetTester tester) => tester.widget<PosterHero>(
    find.ancestor(
      of: find.byType(MoviePoster),
      matching: find.byType(PosterHero),
    ),
  );

  Future<void> pumpWith(WidgetTester tester, MovieDetails details) async {
    await tester.pumpWidget(screen());
    repository.completeDetails(details);
    await tester.pump();
    // A conta chega às marcas um quadro depois de elas montarem.
    await tester.pump();
  }

  // O `MaterialApp` tira o tamanho da view, e não do `MediaQuery` de fora:
  // a tela estreita precisa vir do `tester.view`.
  Future<void> pumpNarrow(WidgetTester tester, {double textScale = 1.5}) {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      screen(
        mediaQuery: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      ),
    );
  }

  testWidgets('deve mostrar onde assistir ao filme no Brasil', (tester) async {
    await pumpWith(
      tester,
      MovieDetails(
        id: 7,
        title: 'Duna',
        overview: '',
        watchOptions: WatchOptions(
          rentOrBuy: const [WatchProvider(id: 2, name: 'Apple TV')],
        ),
      ),
    );

    expect(find.byType(WatchSection), findsOneWidget);
  });

  group('carregando', () {
    testWidgets('deve mostrar o skeleton, sem spinner', (tester) async {
      await tester.pumpWidget(screen());

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.bySemanticsLabel(l10n.movieDetailsLoading), findsOneWidget);
    });

    testWidgets('não deve vazar com fonte 1.5x numa tela de 320dp', (
      tester,
    ) async {
      await pumpNarrow(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('deve pôr o pôster onde o conteúdo vai aparecer no tablet', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1200, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(screen());
      final skeletonLeft = tester.getTopLeft(find.byType(PosterSkeleton)).dx;

      repository.completeDetails(complete);
      await tester.pump();

      expect(tester.getTopLeft(find.byType(MoviePoster)).dx, skeletonLeft);
    });

    testWidgets('deve mostrar o pôster da grade enquanto carrega', (
      tester,
    ) async {
      await tester.pumpWidget(screen(preview: preview));

      expect(
        tester.widget<MoviePoster>(find.byType(MoviePoster)).posterPath,
        preview.posterPath,
      );
    });

    testWidgets('deve pôr o pôster da grade no Hero do filme', (tester) async {
      await tester.pumpWidget(screen(preview: preview));

      expect(heroOfPoster(tester).movieId, 7);
    });

    testWidgets(
      'deve pôr o placeholder no Hero quando o filme não tem pôster',
      (tester) async {
        await tester.pumpWidget(
          screen(preview: const Movie(id: 7, title: 'Sem pôster')),
        );

        expect(
          (
            heroOfPoster(tester).movieId,
            find.byIcon(Icons.movie_outlined).evaluate().length,
            find.byType(PosterSkeleton).evaluate().length,
          ),
          (7, 1, 0),
        );
      },
    );

    testWidgets('não deve criar o Hero sem o filme da grade', (tester) async {
      await tester.pumpWidget(screen());

      expect(find.byType(PosterHero), findsNothing);
    });
  });

  group('não encontrado', () {
    Future<void> pumpNotFound(WidgetTester tester) async {
      await tester.pumpWidget(screen());
      repository.failDetails(const NotFoundFailure());
      await tester.pump();
    }

    testWidgets('deve avisar que o filme não foi encontrado', (tester) async {
      await pumpNotFound(tester);

      expect(find.text(l10n.movieNotFound), findsOneWidget);
    });

    testWidgets('não deve oferecer tentar de novo', (tester) async {
      await pumpNotFound(tester);

      expect(find.byType(RetryButton), findsNothing);
    });

    testWidgets('deve anunciar o aviso ao leitor de tela', (tester) async {
      await pumpNotFound(tester);

      expect(
        tester.getSemantics(find.text(l10n.movieNotFound)),
        isSemantics(isLiveRegion: true),
      );
    });
  });

  group('erro', () {
    Future<void> pumpError(WidgetTester tester) async {
      await tester.pumpWidget(screen());
      repository.failDetails(const NetworkFailure());
      await tester.pump();
    }

    testWidgets('deve mostrar a mensagem da falha', (tester) async {
      await pumpError(tester);

      expect(find.text(l10n.failureNetwork), findsOneWidget);
    });

    testWidgets('deve pedir de novo ao tocar em tentar de novo', (
      tester,
    ) async {
      await pumpError(tester);

      await tester.tap(find.byType(RetryButton));
      await tester.pump();

      expect(repository.requestedDetails, [7, 7]);
    });

    testWidgets('não deve vazar com fonte 1.5x numa tela de 320dp', (
      tester,
    ) async {
      await pumpNarrow(tester);
      repository.failDetails(const RateLimitFailure());
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('transição entre estados', () {
    Finder entering(Finder content) =>
        find.ancestor(of: content, matching: find.byType(StateFadeIn));

    testWidgets('deve entrar o não encontrado com transição', (tester) async {
      await tester.pumpWidget(screen());
      repository.failDetails(const NotFoundFailure());
      await tester.pump();

      expect(entering(find.text(l10n.movieNotFound)), findsOneWidget);
    });

    testWidgets('deve entrar o erro com transição', (tester) async {
      await tester.pumpWidget(screen());
      repository.failDetails(const NetworkFailure());
      await tester.pump();

      expect(entering(find.text(l10n.failureNetwork)), findsOneWidget);
    });

    // O pôster passa do skeleton ao conteúdo sem sair do lugar: um fade o
    // apagaria e acenderia de novo.
    testWidgets('não deve animar o pôster quando os detalhes chegam', (
      tester,
    ) async {
      await pumpWith(
        tester,
        MovieDetails(id: 7, title: 'Duna', overview: ''),
      );

      expect(entering(find.byType(MoviePoster)), findsNothing);
    });
  });

  group('sucesso', () {
    testWidgets('deve mostrar o título na barra e no cabeçalho', (
      tester,
    ) async {
      await pumpWith(tester, complete);

      expect(find.text('Duna: Parte Dois'), findsNWidgets(2));
    });

    testWidgets('deve mostrar data, duração e nota formatadas', (tester) async {
      await pumpWith(tester, complete);

      expect(
        [
          '27/02/2024',
          '2 h 46 min',
          '8,1',
        ].map((text) => find.text(text).evaluate().length),
        [1, 1, 1],
      );
    });

    testWidgets('deve ler a nota com a escala', (tester) async {
      await pumpWith(tester, complete);

      expect(find.bySemanticsLabel(l10n.ratingSemantics(8.14)), findsOneWidget);
    });

    testWidgets('deve descrever o pôster ao leitor de tela', (tester) async {
      await pumpWith(tester, complete);

      expect(
        find.bySemanticsLabel(l10n.detailsPosterOf('Duna: Parte Dois')),
        findsOneWidget,
      );
    });

    testWidgets('deve pôr o pôster no Hero do filme', (tester) async {
      await pumpWith(tester, complete);

      expect(heroOfPoster(tester).movieId, 7);
    });

    testWidgets('deve mostrar as marcas do filme', (tester) async {
      await pumpWith(tester, complete);

      expect(find.byType(ShelfMarksBar), findsOneWidget);
    });

    testWidgets('deve mostrar as marcas desligadas sem conta', (tester) async {
      await pumpWith(tester, complete);

      expect(find.widgetWithText(FilterChip, l10n.shelfMarkWatched), findsOne);
    });

    testWidgets('deve pôr as marcas entre o cabeçalho e os gêneros', (
      tester,
    ) async {
      await pumpWith(tester, complete);

      final marksTop = tester.getTopLeft(find.byType(ShelfMarksBar)).dy;
      expect(
        (
          marksTop > tester.getBottomLeft(find.byType(PosterHero)).dy,
          marksTop <
              tester.getTopLeft(find.text('Ficção científica, Aventura')).dy,
        ),
        (true, true),
      );
    });

    // Um rótulo com borda parece o botão das marcas logo acima (sessão 050).
    testWidgets('deve mostrar os gêneros em texto corrido', (tester) async {
      await pumpWith(tester, complete);

      expect(find.text('Ficção científica, Aventura'), findsOneWidget);
    });

    testWidgets('deve mostrar a sinopse com o título da seção', (tester) async {
      await pumpWith(tester, complete);

      expect(
        [
          l10n.detailsOverviewTitle,
          'Paul Atreides se une a Chani e aos Fremen.',
        ].map((text) => find.text(text).evaluate().length),
        [1, 1],
      );
    });

    testWidgets('deve mostrar uma pessoa por membro do elenco', (tester) async {
      await pumpWith(tester, complete);

      expect(find.byType(CastMemberCard), findsNWidgets(15));
    });

    testWidgets('deve ler nome e personagem num nó só', (tester) async {
      await pumpWith(tester, complete);

      expect(
        find.bySemanticsLabel(
          l10n.castMemberSemantics('Pessoa 0', 'Personagem 0'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('deve mostrar a seção de trailers', (tester) async {
      await pumpWith(tester, complete);

      expect(find.text(l10n.detailsTrailersTitle), findsOneWidget);
    });

    testWidgets('deve mostrar os trailers do filme', (tester) async {
      await pumpWith(tester, complete);

      expect(
        tester.widget<TrailerList>(find.byType(TrailerList)).trailers,
        complete.trailers,
      );
    });

    testWidgets('deve pôr os trailers depois do elenco', (tester) async {
      await pumpWith(tester, complete);

      expect(
        tester.getTopLeft(find.text(l10n.detailsTrailersTitle)).dy,
        greaterThan(tester.getTopLeft(find.text(l10n.detailsCastTitle)).dy),
      );
    });

    testWidgets('deve marcar o título dos trailers como cabeçalho', (
      tester,
    ) async {
      await pumpWith(tester, complete);
      // Fora da tela, o nó vem marcado como escondido.
      await tester.ensureVisible(find.text(l10n.detailsTrailersTitle));
      await tester.pump();

      expect(
        tester.getSemantics(find.text(l10n.detailsTrailersTitle)),
        matchesSemantics(label: l10n.detailsTrailersTitle, isHeader: true),
      );
    });

    testWidgets('não deve vazar com fonte 1.5x numa tela de 320dp', (
      tester,
    ) async {
      await pumpNarrow(tester);
      repository.completeDetails(complete);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets('não deve vazar com fonte 2x (o máximo do Android) em 320dp', (
      tester,
    ) async {
      await pumpNarrow(tester, textScale: 2);
      repository.completeDetails(complete);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('dados ausentes', () {
    testWidgets('deve avisar que não há sinopse', (tester) async {
      await pumpWith(tester, bare);

      expect(find.text(l10n.detailsNoOverview), findsOneWidget);
    });

    testWidgets('não deve mostrar seção de elenco sem elenco', (tester) async {
      await pumpWith(tester, bare);

      expect(find.text(l10n.detailsCastTitle), findsNothing);
    });

    testWidgets('não deve mostrar seção de trailers sem trailers', (
      tester,
    ) async {
      await pumpWith(tester, bare);

      expect(find.text(l10n.detailsTrailersTitle), findsNothing);
    });

    // A lista exata de textos pega também um traço ou "desconhecido" no
    // lugar do que falta, e não depende do formato da data ou da duração.
    testWidgets('deve mostrar só o título e a sinopse ausente', (tester) async {
      await pumpWith(tester, bare);

      expect(
        tester
            .widgetList<Text>(
              find.descendant(
                of: find.byType(MovieDetailsContent),
                matching: find.byType(Text),
              ),
            )
            .map((text) => text.data),
        [
          'Filme Sem Nada',
          l10n.shelfMarkWatched,
          l10n.shelfMarkWatchlist,
          l10n.shelfMarkFavorite,
          l10n.addToListAction,
          l10n.detailsOverviewTitle,
          l10n.detailsNoOverview,
        ],
      );
    });

    // Sem título não há cópia válida para a Estante (decisão 013).
    testWidgets('não deve mostrar as marcas sem título', (tester) async {
      await pumpWith(tester, MovieDetails(id: 7, title: '', overview: ''));

      expect(find.byType(ShelfMarksBar), findsNothing);
    });

    testWidgets('não deve mostrar a estrela da nota', (tester) async {
      await pumpWith(tester, bare);

      expect(find.byIcon(Icons.star), findsNothing);
    });

    testWidgets('deve ler só o nome de quem vem sem personagem', (
      tester,
    ) async {
      await pumpWith(
        tester,
        MovieDetails(
          id: 7,
          title: 'Filme',
          overview: '',
          cast: [const CastMember(id: 1, name: 'Pessoa', character: '')],
        ),
      );

      expect(find.bySemanticsLabel('Pessoa'), findsOneWidget);
    });
  });

  group('transição', () {
    const gridWidth = 60.0;

    // Uma grade de um pôster só, que empilha os detalhes como a aba faz.
    Future<void> pumpGrid(WidgetTester tester) => tester.pumpWidget(
      shelfProviders(
        testApp(
          home: Builder(
            builder: (context) => Align(
              alignment: Alignment.bottomRight,
              child: SizedBox(
                width: gridWidth,
                child: PosterHero(
                  movieId: 7,
                  child: MoviePoster(
                    movie: preview,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) {
                            final notifier = MovieDetailsNotifier(
                              repository: repository,
                              movieId: 7,
                            );
                            unawaited(notifier.load());
                            return notifier;
                          },
                          child: MovieDetailsScreen(
                            preview: preview,
                            onMovieTap: tapped.add,
                            onCastTap: (_) {},
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> tapAndFlyHalfway(WidgetTester tester) async {
      await tester.tap(find.byType(MoviePoster));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('deve voar com o pôster da grade até os detalhes', (
      tester,
    ) async {
      await pumpGrid(tester);

      await tapAndFlyHalfway(tester);

      expect(
        tester.getSize(find.byType(MoviePoster)).width,
        inExclusiveRange(gridWidth, AppSizes.detailsPosterWidth),
      );
    });

    testWidgets('deve seguir voando quando o filme chega no meio do voo', (
      tester,
    ) async {
      await pumpGrid(tester);
      await tapAndFlyHalfway(tester);

      repository.completeDetails(complete);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(MoviePoster), findsOneWidget);
    });

    testWidgets('não deve ler o pôster duas vezes durante o voo', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpGrid(tester);

      await tapAndFlyHalfway(tester);

      expect(find.bySemanticsLabel(preview.title), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('deve voar de volta à grade ao voltar', (tester) async {
      await pumpGrid(tester);
      // O pulso do skeleton não para: o filme chega antes do `pumpAndSettle`.
      await tester.tap(find.byType(MoviePoster));
      await tester.pump();
      repository.completeDetails(complete);
      await tester.pumpAndSettle();

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        tester.getSize(find.byType(MoviePoster)).width,
        inExclusiveRange(gridWidth, AppSizes.detailsPosterWidth),
      );
    });
  });

  // Testes de caracterização (decisão 020): a tela já passava na auditoria.
  group('acessibilidade num celular estreito', () {
    Future<void> answer(WidgetTester tester, MovieDetails details) async {
      repository.completeDetails(details);
      await tester.pump();
      await tester.pump();
    }

    // Sem pôster nem foto: com URL, o `cached_network_image` pede o
    // `path_provider`, que não existe no teste (decisão 020).
    final withoutImages = MovieDetails(
      id: complete.id,
      title: complete.title,
      overview: complete.overview,
      releaseDate: complete.releaseDate,
      runtime: complete.runtime,
      voteAverage: complete.voteAverage,
      genres: complete.genres,
      cast: [
        for (final member in complete.cast)
          CastMember(
            id: member.id,
            name: member.name,
            character: member.character,
          ),
      ],
      trailers: complete.trailers,
    );

    final states = <String, Future<void> Function(WidgetTester)>{
      'carregando': (_) async {},
      'no sucesso': (tester) => answer(tester, withoutImages),
      'no fim do sucesso, com elenco e trailers': (tester) async {
        await answer(tester, withoutImages);
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -5000),
        );
        await tester.pump();
      },
      'sem os dados opcionais': (tester) => answer(tester, bare),
      'no erro': (tester) async {
        repository.failDetails(const NetworkFailure());
        await tester.pump();
      },
      'no não encontrado': (tester) async {
        repository.failDetails(const NotFoundFailure());
        await tester.pump();
      },
    };
    for (final MapEntry(key: state, value: reach) in states.entries) {
      testWidgets('deve ser acessível $state', (tester) async {
        useNarrowPhone(tester);
        await tester.pumpWidget(screen());
        await reach(tester);

        await expectAccessible(tester);
      });

      testWidgets('deve ser acessível $state com a fonte 2x', (tester) async {
        useNarrowPhone(tester);
        useLargeFont(tester);
        await tester.pumpWidget(screen());
        await reach(tester);

        await expectAccessible(tester);
      });
    }
  });

  group('recomendados', () {
    const duna = Movie(id: 8, title: 'Filme 8');
    final details = MovieDetails(
      id: 7,
      title: 'Filme 7',
      // Comprida, para as marcas saírem da tela no fim da rolagem em vez de
      // pararem cortadas pela barra do topo.
      overview: 'Sinopse do título. ' * 20,
      recommendations: const [
        duna,
        Movie(id: 9, title: ''),
      ],
    );

    Future<void> pumpDetails(WidgetTester tester, MovieDetails details) async {
      await tester.pumpWidget(screen());
      repository.completeDetails(details);
      await tester.pump();
    }

    testWidgets('deve mostrar a seção com os títulos', (tester) async {
      await pumpDetails(tester, details);

      expect(
        tester
            .widgetList<RecommendedCard>(find.byType(RecommendedCard))
            .map((card) => card.title),
        ['Filme 8', 'Filme sem título'],
      );
    });

    testWidgets('deve avisar qual título foi tocado', (tester) async {
      await pumpDetails(tester, details);

      final card = find.widgetWithText(RecommendedCard, 'Filme 8');
      await tester.ensureVisible(card);
      await tester.tap(card);

      expect(tapped, [duna]);
    });

    testWidgets('não deve voar com o pôster de um recomendado', (tester) async {
      await pumpDetails(tester, details);

      expect(
        find.descendant(
          of: find.byType(RecommendedCard),
          matching: find.byType(Hero),
        ),
        findsNothing,
      );
    });

    testWidgets('não deve mostrar a seção sem recomendados', (tester) async {
      await pumpDetails(
        tester,
        MovieDetails(id: 7, title: 'Filme 7', overview: ''),
      );

      expect(find.text('Recomendados'), findsNothing);
    });

    testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
      useNarrowPhone(tester);
      useLargeFont(tester);
      await pumpDetails(tester, details);
      await tester.ensureVisible(find.byType(RecommendedCard).first);
      await tester.pumpAndSettle();

      await expectAccessible(tester);
    });
  });
}
