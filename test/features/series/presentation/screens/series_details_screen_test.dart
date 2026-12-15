import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/cast_member.dart';
import 'package:ja_vi_esse_filme/core/details/cast_member_card.dart';
import 'package:ja_vi_esse_filme/core/details/trailer.dart';
import 'package:ja_vi_esse_filme/core/details/trailer_list.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/links/external_link_opener.dart';
import 'package:ja_vi_esse_filme/core/theme/app_sizes.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/screens/series_details_screen.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/series_details_notifier.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_details_content.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/widgets/series_poster_hero.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_link_opener.dart';
import '../../../../helpers/fake_series_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late FakeSeriesRepository repository;

  setUp(() => repository = FakeSeriesRepository());

  // Sem pôster nem foto: com URL, o `cached_network_image` pede o
  // `path_provider`, que não existe no teste (decisão 020).
  final complete = SeriesDetails(
    id: 7,
    title: 'A Guerra dos Tronos',
    overview: 'Sete famílias nobres lutam por Westeros.',
    firstAirDate: DateTime(2011, 4, 17),
    seasonCount: 8,
    voteAverage: 8.46,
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
      child: SeriesDetailsScreen(preview: preview),
    ),
  );

  Widget screen({Series? preview}) =>
      testApp(home: detailsScreen(preview: preview));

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

    testWidgets('deve mostrar estreia, temporadas e nota no cabeçalho', (
      tester,
    ) async {
      await pumpWith(tester, complete);

      expect(textsOf(tester).take(4), [
        'A Guerra dos Tronos',
        '17/04/2011',
        '8 temporadas',
        '8,5',
      ]);
    });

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
          find.widgetWithText(Chip, 'Drama').evaluate().length,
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

  group('acessibilidade num celular estreito', () {
    final states = <String, Future<void> Function(WidgetTester)>{
      'carregando': (_) async {},
      'no sucesso': (tester) async {
        repository.completeDetails(complete);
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
}
