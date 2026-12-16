import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/widgets/list_rows_skeleton.dart';
import 'package:ja_vi_esse_filme/core/widgets/retry_button.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/season.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/screens/season_screen.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/season_notifier.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_series_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  late FakeSeriesRepository repository;

  setUp(() => repository = FakeSeriesRepository());

  final complete = Season(
    number: 1,
    name: 'Temporada 1',
    episodes: [
      Episode(
        number: 1,
        name: 'O Inverno Está Chegando',
        overview: 'Ned Stark recebe uma visita que muda tudo. ' * 12,
        airDate: DateTime(2011, 4, 17),
        runtime: const Duration(minutes: 62),
      ),
      const Episode(number: 2, name: ''),
    ],
  );

  Future<void> pumpScreen(WidgetTester tester, {int? seasonNumber = 1}) =>
      tester.pumpWidget(
        testApp(
          home: ChangeNotifierProvider(
            create: (_) {
              final notifier = SeasonNotifier(
                repository: repository,
                seriesId: 7,
                seasonNumber: seasonNumber,
              );
              unawaited(notifier.load());
              return notifier;
            },
            child: const SeasonScreen(),
          ),
        ),
      );

  Future<void> pumpWith(WidgetTester tester, Season season) async {
    await pumpScreen(tester);
    repository.completeSeason(season);
    await tester.pump();
  }

  testWidgets('deve mostrar o skeleton enquanto carrega', (tester) async {
    await pumpScreen(tester);

    expect(
      [find.byType(ListRowsSkeleton), repository.requestedSeasons],
      [
        findsOneWidget,
        [(7, 1)],
      ],
    );
  });

  testWidgets('deve avisar que a temporada não existe', (tester) async {
    await pumpScreen(tester);
    repository.failSeason(const NotFoundFailure());
    await tester.pump();

    expect(find.text(l10n.seasonNotFound), findsOneWidget);
  });

  testWidgets('deve avisar do número inválido sem gastar pedido', (
    tester,
  ) async {
    await pumpScreen(tester, seasonNumber: null);
    await tester.pump();

    expect(
      [find.text(l10n.seasonNotFound), repository.requestedSeasons],
      [findsOneWidget, isEmpty],
    );
  });

  testWidgets('deve pedir de novo depois do erro', (tester) async {
    await pumpScreen(tester);
    repository.failSeason(const NetworkFailure());
    await tester.pump();

    await tester.tap(find.byType(RetryButton));
    await tester.pump();

    expect(repository.requestedSeasons, [(7, 1), (7, 1)]);
  });

  testWidgets('deve dizer quando não há episódios', (tester) async {
    await pumpWith(
      tester,
      Season(number: 1, name: 'Temporada 1', episodes: const []),
    );

    expect(find.text(l10n.seasonNoEpisodes), findsOneWidget);
  });

  testWidgets('deve mostrar o nome da temporada na barra', (tester) async {
    await pumpWith(tester, complete);

    expect(find.widgetWithText(AppBar, 'Temporada 1'), findsOneWidget);
  });

  testWidgets('deve numerar os episódios, com a data e a duração', (
    tester,
  ) async {
    await pumpWith(tester, complete);

    expect(
      [
        find.text('1. O Inverno Está Chegando'),
        find.text('17/04/2011 · 1 h 2 min'),
        find.text('Episódio 2'),
      ],
      [findsOneWidget, findsOneWidget, findsOneWidget],
    );
  });

  // O TMDB manda "Episódio 3" quando não há nome traduzido.
  testWidgets('não deve repetir o número no nome genérico', (tester) async {
    await pumpWith(
      tester,
      Season(
        number: 1,
        name: '',
        episodes: const [Episode(number: 3, name: 'Episódio 3')],
      ),
    );

    expect(find.text('Episódio 3'), findsOneWidget);
  });

  testWidgets('deve recolher a sinopse longa', (tester) async {
    await pumpWith(tester, complete);

    expect(find.text(l10n.readMore), findsOneWidget);
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpWith(tester, complete);

    await expectAccessible(tester);
  });

  testWidgets('o skeleton não deve vazar numa tela baixa', (tester) async {
    tester.view
      ..physicalSize = const Size(960, 900)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await pumpScreen(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('a sinopse aberta deve continuar aberta ao rolar e voltar', (
    tester,
  ) async {
    await pumpWith(
      tester,
      Season(
        number: 1,
        name: 'Temporada 1',
        episodes: [
          complete.episodes.first,
          for (var i = 2; i < 80; i++) Episode(number: i, name: ''),
        ],
      ),
    );
    await tester.tap(find.text(l10n.readMore));
    // Até o fim do ripple, que sozinho já seguraria o item na lista.
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -4000));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, 4000));
    await tester.pump();

    expect(find.text(l10n.readLess), findsOneWidget);
  });
}
