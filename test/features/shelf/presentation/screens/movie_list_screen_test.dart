import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/l10n/failure_message.dart';
import 'package:ja_vi_esse_filme/core/media/by_media_kind.dart';
import 'package:ja_vi_esse_filme/core/theme/app_motion.dart';
import 'package:ja_vi_esse_filme/core/widgets/state_fade_in.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/entities/app_user.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/entities/auth_state.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/repositories/auth_repository.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/widgets/movie_poster.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/list_name.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/movie_list.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_page.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_title.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/title_copy.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/movie_lists_repository.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/shelf_repository.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/title_copy_source.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/screens/movie_list_screen.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_movie_lists_repository.dart';
import '../../../../helpers/fake_shelf_repository.dart';
import '../../../../helpers/state_entrance.dart';
import '../../../../helpers/test_app.dart';

class _SilentCopySource implements TitleCopySource {
  @override
  Future<TitleCopy> fetchCopy(int movieId) =>
      Future.error(const NetworkFailure());
}

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);
  final ana = AppUser(uid: 'ana123', displayName: 'Ana');
  final terror = MovieList(
    id: 'Lst0aBcDeFgHiJkLmNoP',
    name: ListName('Terror'),
  );

  late FakeMovieListsRepository lists;
  late FakeShelfRepository shelf;
  late FakeAuthRepository auth;

  ShelfTitle movie(int id) => ShelfTitle(
    copy: TitleCopy(titleId: id, title: 'Filme $id'),
    cachedAt: DateTime.now().toUtc(),
    marks: const {},
    lists: {terror.id: DateTime.utc(2026, 11)},
  );

  setUp(() {
    lists = FakeMovieListsRepository();
    shelf = FakeShelfRepository();
    auth = FakeAuthRepository();
  });

  tearDown(() async {
    shelf.close();
    await auth.close();
  });

  Widget app({TextScaler textScaler = TextScaler.noScaling}) {
    final router = GoRouter(
      initialLocation: '/estante/listas/${terror.id}',
      routes: [
        GoRoute(
          path: '/estante',
          builder: (_, _) => const Scaffold(body: Text('estante')),
          routes: [
            GoRoute(
              path: 'listas/:listId',
              builder: (_, state) => MovieListScreen(
                listId: state.pathParameters['listId']!,
                initial: terror,
              ),
              routes: [
                GoRoute(
                  path: 'filme/:id',
                  builder: (_, state) =>
                      Text('detalhes ${state.pathParameters['id']}'),
                ),
              ],
            ),
          ],
        ),
        GoRoute(path: '/descobrir', builder: (_, _) => const Text('descobrir')),
      ],
    );
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: auth),
        Provider<ByMediaKind<ShelfRepository>>.value(value: onlyMovies(shelf)),
        Provider<MovieListsRepository>.value(value: lists),
        Provider<ByMediaKind<TitleCopySource>>.value(
          value: ByMediaKind(
            movies: _SilentCopySource(),
            series: _SilentCopySource(),
          ),
        ),
      ],
      child: testRouterApp(
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        ),
      ),
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    await tester.pumpWidget(app(textScaler: textScaler));
    auth.emit(SignedIn(ana));
    await tester.pump();
    await tester.pump();
    lists.emitLists([terror]);
    await tester.pump();
  }

  Future<void> emitPage(WidgetTester tester, List<ShelfTitle> movies) async {
    lists.emitPage(ShelfPage(titles: movies, hasMore: false));
    await tester.pump();
    await tester.pump();
  }

  Future<void> openMenuItem(WidgetTester tester, String label) async {
    await tester.tap(find.byTooltip(l10n.listsOptions('Terror')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('deve mostrar o nome da lista', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Terror'), findsOneWidget);
  });

  testWidgets('deve assinar os filmes da lista', (tester) async {
    await pumpScreen(tester);

    expect(lists.pageCalls.single.list, terror);
  });

  testWidgets('deve mostrar o vazio da lista', (tester) async {
    await pumpScreen(tester);

    await emitPage(tester, []);

    expect(find.text(l10n.listEmpty), findsOneWidget);
  });

  testWidgets('deve ensinar a tirar um filme acima da grade', (tester) async {
    await pumpScreen(tester);

    await emitPage(tester, [movie(550)]);

    expect(
      tester.getBottomLeft(find.text(l10n.listRemoveHint)).dy,
      lessThan(tester.getTopLeft(find.byType(MoviePoster)).dy),
    );
  });

  testWidgets('deve mostrar os pôsteres da lista', (tester) async {
    await pumpScreen(tester);

    await emitPage(tester, [movie(550)]);

    expect(find.bySemanticsLabel(RegExp('Filme 550')), findsOneWidget);
  });

  testWidgets('deve abrir os Detalhes na pilha da lista', (tester) async {
    await pumpScreen(tester);
    await emitPage(tester, [movie(550)]);

    await tester.tap(find.bySemanticsLabel(RegExp('Filme 550')));
    await tester.pumpAndSettle();

    expect(find.text('detalhes 550'), findsOneWidget);
  });

  Future<void> removeByLongPress(WidgetTester tester) async {
    await tester.longPress(find.bySemanticsLabel(RegExp('Filme 550')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.listRemoveMovie));
    await tester.pump();
  }

  testWidgets('deve tirar o filme pelo toque longo', (tester) async {
    await pumpScreen(tester);
    await emitPage(tester, [movie(550)]);

    await removeByLongPress(tester);

    expect(lists.writes.single.movie?.copy.titleId, 550);
  });

  testWidgets('deve avisar o filme tirado com o desfazer', (tester) async {
    await pumpScreen(tester);
    await emitPage(tester, [movie(550)]);
    await removeByLongPress(tester);

    lists.writes.single.complete();
    await tester.pumpAndSettle();

    expect([
      find.text(l10n.listMovieRemoved),
      find.text(l10n.listUndo),
    ], everyElement(findsOneWidget));
  });

  // Offline, o servidor pode demorar horas (`/revisar` da sessão 029).
  testWidgets('deve mostrar o desfazer antes de o servidor confirmar', (
    tester,
  ) async {
    await pumpScreen(tester);
    await emitPage(tester, [movie(550)]);

    await removeByLongPress(tester);
    await tester.pump();

    expect(find.text(l10n.listUndo), findsOneWidget);
  });

  testWidgets('deve avisar a recusa ao tirar o filme', (tester) async {
    await pumpScreen(tester);
    await emitPage(tester, [movie(550)]);
    await removeByLongPress(tester);

    lists.writes.single.fail(const RateLimitFailure());
    await tester.pumpAndSettle();

    expect(
      find.text(failureMessage(l10n, const RateLimitFailure())),
      findsOneWidget,
    );
  });

  testWidgets('deve pôr o filme de volta no desfazer', (tester) async {
    await pumpScreen(tester);
    await emitPage(tester, [movie(550)]);
    await removeByLongPress(tester);
    lists.writes.single.complete();
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.listUndo));
    await tester.pump();

    expect(lists.writes.last.kind, ListWriteKind.add);
  });

  testWidgets('deve renomear pelo menu', (tester) async {
    await pumpScreen(tester);
    // Sem página, o skeleton pulsa e o `pumpAndSettle` não termina.
    await emitPage(tester, []);

    await openMenuItem(tester, l10n.listsRename);
    await tester.enterText(find.byType(TextField), 'Suspense');
    await tester.pump();
    await tester.tap(find.text(l10n.listsSave));
    await tester.pumpAndSettle();

    expect(find.text('Suspense'), findsOneWidget);
  });

  testWidgets('deve voltar para a Estante depois de apagar', (tester) async {
    await pumpScreen(tester);
    // Sem página, o skeleton pulsa e o `pumpAndSettle` não termina.
    await emitPage(tester, []);
    await openMenuItem(tester, l10n.listsDelete);
    await tester.tap(find.widgetWithText(TextButton, l10n.listsDelete));
    await tester.pump();

    lists.writes.single.complete();
    await tester.pumpAndSettle();

    expect(find.text('estante'), findsOneWidget);
  });

  testWidgets('deve mostrar o andamento enquanto apaga', (tester) async {
    await pumpScreen(tester);
    await emitPage(tester, []);
    await openMenuItem(tester, l10n.listsDelete);

    await tester.tap(find.widgetWithText(TextButton, l10n.listsDelete));
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('deve tirar o menu enquanto apaga', (tester) async {
    await pumpScreen(tester);
    await emitPage(tester, []);
    await openMenuItem(tester, l10n.listsDelete);

    await tester.tap(find.widgetWithText(TextButton, l10n.listsDelete));
    await tester.pump();

    expect(find.byTooltip(l10n.listsOptions('Terror')), findsNothing);
  });

  testWidgets('deve dizer que a conta saiu, e não que a lista foi apagada', (
    tester,
  ) async {
    await pumpScreen(tester);

    auth.emit(const SignedOut());
    await tester.pump();

    expect(find.text(l10n.listSignedOut), findsOneWidget);
  });

  testWidgets('deve dizer que a lista foi apagada em outro aparelho', (
    tester,
  ) async {
    await pumpScreen(tester);

    lists.emitLists([]);
    await tester.pump();

    expect(find.text(l10n.listGone), findsOneWidget);
  });

  testWidgets('deve voltar para as listas da lista apagada', (tester) async {
    await pumpScreen(tester);
    lists.emitLists([]);
    await tester.pump();

    await tester.tap(find.text(l10n.listBackToLists));
    await tester.pumpAndSettle();

    expect(find.text('estante'), findsOneWidget);
  });

  group('transição entre estados', () {
    Finder entering(Finder content) =>
        find.ancestor(of: content, matching: find.byType(StateFadeIn));

    testWidgets('deve animar a troca da lista apagada para a conta que saiu', (
      tester,
    ) async {
      await pumpScreen(tester);
      lists.emitLists([]);
      await tester.pump();
      await tester.pump(AppMotion.medium);

      auth.emit(const SignedOut());
      await tester.pump();

      expect(
        entranceOpacity(tester, find.text(l10n.listSignedOut)),
        lessThan(1),
      );
    });

    testWidgets('deve entrar o erro com transição', (tester) async {
      await pumpScreen(tester);

      lists.emitListsError(const NetworkFailure());
      await tester.pump();

      expect(
        entering(find.text(failureMessage(l10n, const NetworkFailure()))),
        findsOneWidget,
      );
    });

    testWidgets('deve entrar a lista apagada com transição', (tester) async {
      await pumpScreen(tester);

      lists.emitLists([]);
      await tester.pump();

      expect(entering(find.text(l10n.listGone)), findsOneWidget);
    });

    testWidgets('deve entrar a conta que saiu com transição', (tester) async {
      await pumpScreen(tester);

      auth.emit(const SignedOut());
      await tester.pump();

      expect(entering(find.text(l10n.listSignedOut)), findsOneWidget);
    });
  });

  testWidgets('deve caber com a fonte grande', (tester) async {
    await pumpScreen(tester, textScaler: const TextScaler.linear(2));

    await emitPage(tester, [movie(550), movie(551)]);

    expect(tester.takeException(), isNull);
  });

  // `/revisar` da sessão 030: com a fila, o "Desfazer" do segundo filme
  // ficava atrás do primeiro e aparecia depois da falha, valendo para um
  // filme que já tinha voltado à grade.
  testWidgets('não deve mostrar o desfazer da remoção que falhou', (
    tester,
  ) async {
    await pumpScreen(tester);
    await emitPage(tester, [movie(550), movie(551)]);
    await removeByLongPress(tester);
    lists.writes.single.complete();
    await tester.pumpAndSettle();

    await tester.longPress(find.bySemanticsLabel(RegExp('Filme 551')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.listRemoveMovie));
    await tester.pump();
    lists.writes.last.fail(const NetworkFailure());
    await tester.pumpAndSettle();

    expect(find.text(l10n.listUndo), findsNothing);
  });

  // Testes de caracterização (decisão 020): a tela já passava na auditoria.
  group('acessibilidade num celular estreito', () {
    final states = <String, Future<void> Function(WidgetTester)>{
      'com os filmes': (tester) => emitPage(tester, [movie(550), movie(551)]),
      'no vazio': (tester) => emitPage(tester, []),
      'com o menu da lista aberto': (tester) async {
        await emitPage(tester, [movie(550)]);
        await tester.tap(find.byTooltip(l10n.listsOptions('Terror')));
        await tester.pumpAndSettle();
      },
      'no diálogo de renomear': (tester) async {
        await emitPage(tester, [movie(550)]);
        await openMenuItem(tester, l10n.listsRename);
      },
      'no diálogo de apagar': (tester) async {
        await emitPage(tester, [movie(550)]);
        await openMenuItem(tester, l10n.listsDelete);
      },
      'no menu do toque longo': (tester) async {
        await emitPage(tester, [movie(550)]);
        await tester.longPress(find.bySemanticsLabel(RegExp('Filme 550')));
        await tester.pumpAndSettle();
      },
      'no aviso da falha com o tentar de novo': (tester) async {
        await emitPage(tester, [movie(550)]);
        await removeByLongPress(tester);
        lists.writes.single.fail(const NetworkFailure());
        await tester.pumpAndSettle();
      },
      'no aviso com o desfazer': (tester) async {
        await emitPage(tester, [movie(550)]);
        await removeByLongPress(tester);
        lists.writes.single.complete();
        await tester.pumpAndSettle();
      },
    };
    final fonts = {'': TextScaler.noScaling, ' com a fonte 2x': largeFont};
    for (final MapEntry(key: state, value: reach) in states.entries) {
      for (final MapEntry(key: font, value: textScaler) in fonts.entries) {
        testWidgets('deve ser acessível $state$font', (tester) async {
          useNarrowPhone(tester);
          await pumpScreen(tester, textScaler: textScaler);
          await reach(tester);

          await expectAccessible(tester);
        });
      }
    }
  });
}
