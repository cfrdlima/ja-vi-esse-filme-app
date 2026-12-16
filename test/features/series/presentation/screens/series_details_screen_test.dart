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
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/entities/app_user.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/entities/auth_state.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/repositories/auth_repository.dart';
import 'package:ja_vi_esse_filme/features/auth/presentation/state/session_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/screens/series_details_screen.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/series_details_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_details_content.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster_hero.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_entry.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_mark.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_title.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/title_copy.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/shelf_repository.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/widgets/shelf_marks_bar.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_link_opener.dart';
import '../../../../helpers/fake_series_repository.dart';
import '../../../../helpers/fake_shelf_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late FakeSeriesRepository repository;
  late FakeShelfRepository movieShelf;
  late FakeShelfRepository seriesShelf;
  late FakeAuthRepository auth;
  late List<Series> tapped;

  setUp(() {
    tapped = [];
    repository = FakeSeriesRepository();
    movieShelf = FakeShelfRepository();
    seriesShelf = FakeShelfRepository();
    // Deslogado: as marcas ficam paradas, sem o pulso do skeleton.
    auth = FakeAuthRepository()..emit(const SignedOut());
  });

  tearDown(() async {
    movieShelf.close();
    seriesShelf.close();
    await auth.close();
  });

  // Sem o `MovieListsRepository`: a série não tem listas (decisão 026), e
  // pedi-lo derrubaria o teste. Acima do `MaterialApp`, como no `main.dart`.
  Widget shelfProviders(Widget app) => MultiProvider(
    providers: [
      Provider<ByMediaKind<ShelfRepository>>.value(
        value: ByMediaKind(movies: movieShelf, series: seriesShelf),
      ),
      Provider<AuthRepository>.value(value: auth),
      ChangeNotifierProvider(create: (_) => SessionNotifier(repository: auth)),
    ],
    child: app,
  );

  // Sem pôster nem foto: com URL, o `cached_network_image` pede o
  // `path_provider`, que não existe no teste (decisão 020).
  final complete = SeriesDetails(
    id: 7,
    title: 'A Guerra dos Tronos',
    // Comprida como as do TMDB: no fim da rolagem, as marcas saem da tela em
    // vez de pararem cortadas pela barra do topo.
    overview: 'Sete famílias nobres lutam por Westeros. ' * 6,
    firstAirDate: DateTime(2011, 4, 17),
    seasonCount: 8,
    voteAverage: 8.46,
    ageRating: AgeRating.from14,
    genres: ['Drama'],
    cast: [
      for (var i = 0; i < 15; i++)
        CastMember(id: i, name: 'Pessoa $i', character: 'Personagem $i'),
    ],
    trailers: [
      Trailer(
        key: 'bjqEWgDVPe0',
        name: 'Trailer oficial',
        kind: TrailerKind.trailer,
        official: true,
        language: 'pt',
      ),
    ],
  );
  final bare = SeriesDetails(id: 7, title: 'Série Sem Nada', overview: '');

  Widget detailsScreen({Series? preview}) => Provider<ExternalLinkOpener>.value(
    value: FakeLinkOpener(),
    child: ChangeNotifierProvider(
      create: (_) {
        final notifier = SeriesDetailsNotifier(
          repository: repository,
          seriesId: 7,
        );
        unawaited(notifier.load());
        return notifier;
      },
      child: SeriesDetailsScreen(
        preview: preview,
        onRecommendedTap: tapped.add,
        onCastTap: (_) {},
        onSeasonTap: (_) {},
      ),
    ),
  );

  Widget screen({Series? preview}) =>
      shelfProviders(testApp(home: detailsScreen(preview: preview)));

  Future<void> pumpWith(WidgetTester tester, SeriesDetails details) async {
    await tester.pumpWidget(screen());
    repository.completeDetails(details);
    await tester.pump();
  }

  Iterable<String?> textsOf(WidgetTester tester) => tester
      .widgetList<Text>(
        find.descendant(
          of: find.byType(SeriesDetailsContent),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.data);

  Object heroTag(WidgetTester tester) =>
      tester.widget<Hero>(find.byType(Hero)).tag;

  testWidgets('deve mostrar onde assistir entre as marcas e os gêneros', (
    tester,
  ) async {
    await pumpWith(
      tester,
      SeriesDetails(
        id: 7,
        title: 'Dark',
        overview: '',
        genres: ['Drama'],
        watchOptions: WatchOptions(
          subscription: const [WatchProvider(id: 8, name: 'Netflix')],
        ),
      ),
    );

    final section = tester.getTopLeft(find.byType(WatchSection)).dy;
    expect(
      section,
      inExclusiveRange(
        tester.getTopLeft(find.byType(ShelfMarksBar)).dy,
        tester.getTopLeft(find.text('Drama')).dy,
      ),
    );
  });

  testWidgets('não deve mostrar onde assistir sem serviço no Brasil', (
    tester,
  ) async {
    await pumpWith(tester, complete);

    expect(find.byType(WatchSection), findsNothing);
  });

  testWidgets('deve anunciar que carrega a série', (tester) async {
    await tester.pumpWidget(screen());

    expect(find.bySemanticsLabel(l10n.seriesDetailsLoading), findsOneWidget);
  });

  testWidgets('deve mostrar o pôster da grade enquanto carrega', (
    tester,
  ) async {
    await tester.pumpWidget(screen(preview: const Series(id: 7, name: 'Dark')));

    expect(
      (find.byType(SeriesPoster).evaluate().length, heroTag(tester)),
      (1, 'series-poster-7'),
    );
  });

  testWidgets(
    'deve avisar que a série não foi encontrada, sem tentar de novo',
    (tester) async {
      await tester.pumpWidget(screen());
      repository.failDetails(const NotFoundFailure());
      await tester.pump();

      expect(
        (
          find.text(l10n.seriesNotFound).evaluate().length,
          find.byType(RetryButton).evaluate().length,
        ),
        (1, 0),
      );
    },
  );

  testWidgets('deve pedir de novo ao tocar em tentar de novo', (tester) async {
    await tester.pumpWidget(screen());
    repository.failDetails(const NetworkFailure());
    await tester.pump();

    await tester.tap(find.byType(RetryButton));
    await tester.pump();

    expect(repository.requestedDetails, [7, 7]);
  });

  group('sucesso', () {
    testWidgets('deve mostrar o nome na barra e no cabeçalho', (tester) async {
      await pumpWith(tester, complete);

      expect(find.text('A Guerra dos Tronos'), findsNWidgets(2));
    });

    testWidgets(
      'deve mostrar estreia, temporadas, classificação e nota no cabeçalho',
      (tester) async {
        await pumpWith(tester, complete);

        expect(textsOf(tester).take(5), [
          'A Guerra dos Tronos',
          '17/04/2011',
          '8 temporadas',
          'A partir de 14 anos',
          '8,5',
        ]);
      },
    );

    testWidgets('deve usar o singular com uma temporada', (tester) async {
      await pumpWith(
        tester,
        SeriesDetails(id: 7, title: 'Nova', overview: '', seasonCount: 1),
      );

      expect(find.text('1 temporada'), findsOneWidget);
    });

    testWidgets('deve mostrar sinopse, gêneros, elenco e trailers', (
      tester,
    ) async {
      await pumpWith(tester, complete);

      expect(
        (
          find.text(complete.overview).evaluate().length,
          find.text('Drama').evaluate().length,
          find.byType(CastMemberCard).evaluate().length,
          find.byType(TrailerList).evaluate().length,
        ),
        (1, 1, 15, 1),
      );
    });

    testWidgets('deve descrever o pôster ao leitor de tela', (tester) async {
      await pumpWith(tester, complete);

      expect(
        find.bySemanticsLabel(l10n.detailsPosterOf('A Guerra dos Tronos')),
        findsOneWidget,
      );
    });

    testWidgets('deve pôr o pôster no Hero da série', (tester) async {
      await pumpWith(tester, complete);

      expect(heroTag(tester), 'series-poster-7');
    });

    // A lista exata pega também um traço no lugar do que falta, e as marcas,
    // que só chegam com a Estante das séries.
    testWidgets('deve mostrar só o nome e a sinopse ausente sem os dados', (
      tester,
    ) async {
      await pumpWith(tester, bare);

      expect(textsOf(tester), [
        'Série Sem Nada',
        l10n.detailsOverviewTitle,
        l10n.detailsNoOverview,
      ]);
    });

    testWidgets('deve avisar na barra quando a série não tem nome', (
      tester,
    ) async {
      await pumpWith(tester, SeriesDetails(id: 7, title: '', overview: ''));

      expect(find.text(l10n.seriesUntitled), findsNWidgets(2));
    });
  });

  group('transição', () {
    const gridWidth = 60.0;
    const preview = Series(id: 7, name: 'A Guerra dos Tronos');

    // Uma grade de um pôster só, que empilha os detalhes como a aba faz.
    Future<void> pumpGrid(WidgetTester tester) => tester.pumpWidget(
      shelfProviders(
        testApp(
          home: Builder(
            builder: (context) => Align(
              alignment: Alignment.bottomRight,
              child: SizedBox(
                width: gridWidth,
                child: SeriesPosterHero(
                  seriesId: 7,
                  child: SeriesPoster(
                    series: preview,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => detailsScreen(preview: preview),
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
      await tester.tap(find.byType(SeriesPoster));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('deve voar com o pôster da grade até os detalhes', (
      tester,
    ) async {
      await pumpGrid(tester);

      await tapAndFlyHalfway(tester);

      expect(
        tester.getSize(find.byType(SeriesPoster)).width,
        inExclusiveRange(gridWidth, AppSizes.detailsPosterWidth),
      );
    });

    testWidgets('deve seguir voando quando a série chega no meio do voo', (
      tester,
    ) async {
      await pumpGrid(tester);
      await tapAndFlyHalfway(tester);

      repository.completeDetails(complete);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(SeriesPoster), findsOneWidget);
    });
  });

  group('marcas da série', () {
    final ana = AppUser(uid: 'ana123', displayName: 'Ana');
    final watchedAt = DateTime.utc(2026, 11, 10);

    Future<void> pumpSignedIn(
      WidgetTester tester, {
      ShelfEntry entry = const NotOnShelf(),
    }) async {
      auth.emit(SignedIn(ana));
      await pumpWith(tester, complete);
      await tester.pump();
      seriesShelf.emit(entry);
      await tester.pump();
    }

    final watched = OnShelf(
      ShelfTitle(
        copy: TitleCopy(titleId: 7, title: 'A Guerra dos Tronos'),
        cachedAt: watchedAt,
        marks: {ShelfMark.watched: watchedAt},
      ),
    );

    testWidgets('deve ler as marcas na Estante das séries', (tester) async {
      await pumpSignedIn(tester);

      expect(seriesShelf.watchedTitleIds, [7]);
    });

    // O mesmo id pode ser um filme e uma série (decisão 026).
    testWidgets('não deve tocar na Estante dos filmes', (tester) async {
      await pumpSignedIn(tester);

      await tester.tap(find.text(l10n.shelfMarkFavorite));
      await tester.pump();

      expect((movieShelf.watchCalls, movieShelf.writes.length), (0, 0));
    });

    testWidgets('deve marcar com a cópia da série', (tester) async {
      await pumpSignedIn(tester);

      await tester.tap(find.text(l10n.shelfMarkFavorite));
      await tester.pump();

      final write = seriesShelf.writes.single;
      expect(
        (write.mark, write.copy?.titleId, write.copy?.title),
        (ShelfMark.favorite, 7, 'A Guerra dos Tronos'),
      );
    });

    testWidgets('deve gravar a nota na série assistida', (tester) async {
      await pumpSignedIn(tester, entry: watched);

      await tester.tap(find.byKey(const ValueKey('diary-star-4')));
      await tester.pump();

      expect(seriesShelf.personalWrites.single.field, PersonalField.rating);
    });

    testWidgets('deve mostrar o dia na série assistida', (tester) async {
      await pumpSignedIn(tester, entry: watched);

      expect(find.text(l10n.diaryDayLabel), findsOneWidget);
    });

    testWidgets('não deve oferecer as listas, que são só de filmes', (
      tester,
    ) async {
      await pumpSignedIn(tester, entry: watched);

      expect(
        (
          find.byType(ShelfMarksBar).evaluate().length,
          find.text(l10n.addToListAction).evaluate().length,
        ),
        (1, 0),
      );
    });

    testWidgets('não deve mostrar as marcas na série sem título', (
      tester,
    ) async {
      await pumpWith(tester, SeriesDetails(id: 7, title: '', overview: ''));

      expect(find.byType(ShelfMarksBar), findsNothing);
    });
  });

  group('acessibilidade num celular estreito', () {
    final states = <String, Future<void> Function(WidgetTester)>{
      'carregando': (_) async {},
      'no sucesso': (tester) async {
        repository.completeDetails(complete);
        await tester.pump();
      },
      'com a série assistida': (tester) async {
        auth.emit(SignedIn(AppUser(uid: 'ana123', displayName: 'Ana')));
        repository.completeDetails(complete);
        await tester.pump();
        await tester.pump();
        final watchedAt = DateTime.utc(2026, 11, 10);
        seriesShelf.emit(
          OnShelf(
            ShelfTitle(
              copy: TitleCopy(titleId: 7, title: 'A Guerra dos Tronos'),
              cachedAt: watchedAt,
              marks: {ShelfMark.watched: watchedAt},
            ),
          ),
        );
        await tester.pump();
      },
      'no fim do sucesso': (tester) async {
        repository.completeDetails(complete);
        await tester.pump();
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -5000),
        );
        await tester.pump();
      },
      'no erro': (tester) async {
        repository.failDetails(const NetworkFailure());
        await tester.pump();
      },
      'na não encontrada': (tester) async {
        repository.failDetails(const NotFoundFailure());
        await tester.pump();
      },
    };
    for (final MapEntry(key: state, value: reach) in states.entries) {
      for (final largeFont in [false, true]) {
        testWidgets(
          'deve ser acessível $state${largeFont ? ' com a fonte 2x' : ''}',
          (tester) async {
            useNarrowPhone(tester);
            if (largeFont) useLargeFont(tester);
            await tester.pumpWidget(screen());
            await reach(tester);

            await expectAccessible(tester);
          },
        );
      }
    }
  });

  group('recomendados', () {
    const duna = Series(id: 8, name: 'Série 8');
    final details = SeriesDetails(
      id: 7,
      title: 'Série 7',
      // Comprida, para as marcas saírem da tela no fim da rolagem em vez de
      // pararem cortadas pela barra do topo.
      overview: 'Sinopse do título. ' * 20,
      recommendations: const [
        duna,
        Series(id: 9, name: ''),
      ],
    );

    Future<void> pumpDetails(WidgetTester tester, SeriesDetails details) async {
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
        ['Série 8', 'Série sem título'],
      );
    });

    testWidgets('deve avisar qual título foi tocado', (tester) async {
      await pumpDetails(tester, details);

      final card = find.widgetWithText(RecommendedCard, 'Série 8');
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
        SeriesDetails(id: 7, title: 'Série 7', overview: ''),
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

  group('próximo episódio', () {
    Future<void> pumpNext(
      WidgetTester tester, {
      UpcomingEpisode? next,
      SeriesStatus? status,
    }) => pumpWith(
      tester,
      SeriesDetails(
        id: 7,
        title: 'Série',
        overview: '',
        nextEpisode: next,
        status: status,
      ),
    );

    // Relativas a hoje: com data fixa, o teste venceria.
    final tomorrow = DateUtils.addDaysToDate(
      DateUtils.dateOnly(DateTime.now()),
      1,
    );
    final yesterday = DateUtils.addDaysToDate(tomorrow, -2);

    testWidgets('deve dizer a data, a temporada e o episódio', (tester) async {
      await pumpNext(
        tester,
        next: UpcomingEpisode(season: 3, number: 4, airDate: tomorrow),
        status: SeriesStatus.returning,
      );

      expect(
        find.text(
          'Próximo episódio: ${l10n.releaseDate(tomorrow)} '
          '(temporada 3, episódio 4)',
        ),
        findsOneWidget,
      );
    });

    testWidgets('o especial não deve aparecer como temporada 0', (
      tester,
    ) async {
      await pumpNext(
        tester,
        next: UpcomingEpisode(season: 0, number: 4, airDate: tomorrow),
      );

      expect(find.text(l10n.seriesNextSpecial(tomorrow)), findsOneWidget);
    });

    testWidgets('um episódio que já foi ao ar não é o próximo', (tester) async {
      await pumpNext(
        tester,
        next: UpcomingEpisode(season: 3, number: 4, airDate: yesterday),
        status: SeriesStatus.returning,
      );

      expect(find.text(l10n.seriesNextUnknown), findsOneWidget);
    });

    testWidgets('sem data marcada, deve dizer que ainda não há', (
      tester,
    ) async {
      await pumpNext(tester, status: SeriesStatus.returning);

      expect(find.text(l10n.seriesNextUnknown), findsOneWidget);
    });

    testWidgets('deve dizer que a série acabou', (tester) async {
      await pumpNext(tester, status: SeriesStatus.ended);

      expect(find.text(l10n.seriesEnded), findsOneWidget);
    });

    testWidgets('deve dizer que a série foi cancelada', (tester) async {
      await pumpNext(tester, status: SeriesStatus.canceled);

      expect(find.text(l10n.seriesCanceled), findsOneWidget);
    });
  });
}
