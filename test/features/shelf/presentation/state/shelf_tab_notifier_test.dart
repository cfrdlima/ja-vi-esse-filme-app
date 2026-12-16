import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_state.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/entities/app_user.dart';
import 'package:ja_vi_esse_filme/features/auth/domain/entities/auth_state.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/rating.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_mark.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_page.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_title.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/title_copy.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/title_copy_source.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/usecases/expired_copy_renewer.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/state/shelf_tab_notifier.dart';
import 'package:ja_vi_esse_filme/features/shelf/presentation/state/shelf_tab_state.dart';

import '../../../../helpers/fake_shelf_repository.dart';

/// Responde na hora com uma cópia nova e grava os pedidos.
class _CopySource implements TitleCopySource {
  final List<int> requestedIds = [];

  @override
  Future<TitleCopy> fetchCopy(int movieId) async {
    requestedIds.add(movieId);
    return TitleCopy(titleId: movieId, title: 'Novo $movieId');
  }
}

/// Fica pendente até o teste responder.
class _PendingCopySource extends _CopySource {
  final _answer = Completer<TitleCopy>();

  @override
  Future<TitleCopy> fetchCopy(int movieId) {
    requestedIds.add(movieId);
    return _answer.future;
  }

  void answer() => _answer.complete(TitleCopy(titleId: 7, title: 'Novo 7'));
}

void main() {
  late FakeShelfRepository shelf;
  late StreamController<AuthState> account;
  late _CopySource source;
  late List<ExpiredCopyRenewer> renewers;
  late ShelfTabNotifier notifier;

  final now = DateTime.utc(2026, 11, 17);
  final ana = AppUser(uid: 'ana123', displayName: 'Ana');
  final bia = AppUser(uid: 'bia456', displayName: 'Bia');

  ShelfTitle movie(int id, {DateTime? cachedAt}) => ShelfTitle(
    copy: TitleCopy(titleId: id, title: 'Filme $id'),
    cachedAt: cachedAt ?? now,
    marks: {ShelfMark.watchlist: now},
  );

  ShelfPage page(List<int> ids, {bool hasMore = false}) =>
      ShelfPage(titles: [for (final id in ids) movie(id)], hasMore: hasMore);

  ShelfTabReady ready() => switch (notifier.state) {
    final ShelfTabReady state => state,
    final other => fail('esperava a aba pronta, veio $other'),
  };

  Future<void> signInAs(AppUser user) async {
    account.add(SignedIn(user));
    await pumpEventQueue();
  }

  Future<void> emitPage(ShelfPage page) async {
    shelf.emitShelf(page);
    await pumpEventQueue();
  }

  Future<void> emitError(Failure failure) async {
    shelf.emitShelfError(failure);
    await pumpEventQueue();
  }

  ShelfTabNotifier newNotifier() => ShelfTabNotifier(
    watchPage: (limit) => shelf.watchShelf(ShelfMark.watchlist, limit: limit),
    watchRated: (minimum, limit) => shelf.watchRated(minimum, limit: limit),
    account: account.stream,
    newRenewer: () {
      final renewer = ExpiredCopyRenewer(
        shelf: shelf,
        source: source,
        now: () => now,
      );
      renewers.add(renewer);
      return renewer;
    },
  );

  setUp(() {
    shelf = FakeShelfRepository();
    account = StreamController<AuthState>.broadcast();
    source = _CopySource();
    renewers = [];
    notifier = newNotifier();
  });

  tearDown(() async {
    notifier.dispose();
    await account.close();
  });

  group('ShelfTabNotifier', () {
    group('conta', () {
      test('deve começar carregando antes de saber a conta', () {
        expect(notifier.state, isA<ShelfTabLoading>());
      });

      test('deve ficar deslogado sem ninguém logado', () async {
        account.add(const SignedOut());
        await pumpEventQueue();

        expect(notifier.state, isA<ShelfTabSignedOut>());
      });

      test('deve tratar o erro da conta como deslogado', () async {
        account.addError(const NetworkFailure());
        await pumpEventQueue();

        expect(notifier.state, isA<ShelfTabSignedOut>());
      });

      test('deve assinar a aba da marca com o primeiro limite', () async {
        await signInAs(ana);

        expect(shelf.shelfCalls, [
          (mark: ShelfMark.watchlist, limit: ShelfTabNotifier.pageSize),
        ]);
      });

      test('deve carregar até a primeira página', () async {
        await signInAs(ana);

        expect(notifier.state, isA<ShelfTabLoading>());
      });

      test('não deve assinar de novo com a mesma conta', () async {
        await signInAs(ana);
        await signInAs(ana);

        expect(shelf.shelfCalls, hasLength(1));
      });

      test('deve assinar de novo quando a conta muda', () async {
        await signInAs(ana);
        await signInAs(bia);

        expect(shelf.shelfCalls, hasLength(2));
      });

      test('deve parar de ouvir a aba no logout', () async {
        await signInAs(ana);

        account.add(const SignedOut());
        await pumpEventQueue();

        expect(shelf.activeShelves, 0);
      });

      test('deve voltar ao primeiro limite quando a conta muda', () async {
        await signInAs(ana);
        await emitPage(page([1], hasMore: true));
        notifier.loadMore();
        await pumpEventQueue();

        await signInAs(bia);

        expect(shelf.shelfCalls.last.limit, ShelfTabNotifier.pageSize);
      });
    });

    group('página', () {
      test('deve mostrar os filmes da página', () async {
        await signInAs(ana);

        await emitPage(page([2, 1]));

        expect(ready().titles.map((m) => m.copy.titleId), [2, 1]);
      });

      test('deve ficar vazia sem filmes na marca', () async {
        await signInAs(ana);

        await emitPage(page([]));

        expect(notifier.state, isA<ShelfTabEmpty>());
      });

      test('deve dizer se há mais filmes', () async {
        await signInAs(ana);

        await emitPage(page([1], hasMore: true));

        expect(ready().hasMore, isTrue);
      });

      test('deve mostrar o erro da primeira página', () async {
        await signInAs(ana);

        await emitError(const NetworkFailure());

        expect(notifier.state, isA<ShelfTabError>());
      });

      test('deve assinar de novo no tentar de novo', () async {
        await signInAs(ana);
        await emitError(const NetworkFailure());

        notifier.retry();
        await pumpEventQueue();

        expect(shelf.shelfCalls, hasLength(2));
      });

      test('deve carregar de novo no tentar de novo', () async {
        await signInAs(ana);
        await emitError(const NetworkFailure());

        notifier.retry();
        await pumpEventQueue();

        expect(notifier.state, isA<ShelfTabLoading>());
      });

      test('deve manter os filmes com o erro depois da página', () async {
        await signInAs(ana);
        await emitPage(page([1]));

        await emitError(const NetworkFailure());

        expect(ready().titles, hasLength(1));
      });

      test('deve guardar o erro depois da página para o rodapé', () async {
        await signInAs(ana);
        await emitPage(page([1]));

        await emitError(const NetworkFailure());

        expect(
          ready().nextPage,
          isA<NextPageFailed>().having(
            (s) => s.failure,
            'failure',
            isA<NetworkFailure>(),
          ),
        );
      });

      test('deve mostrar o erro quando a aba vazia recebe um erro', () async {
        await signInAs(ana);
        await emitPage(page([]));

        await emitError(const NetworkFailure());

        expect(notifier.state, isA<ShelfTabError>());
      });

      test('deve carregar no tentar de novo da aba vazia com erro', () async {
        await signInAs(ana);
        await emitPage(page([]));
        await emitError(const NetworkFailure());

        notifier.retry();
        await pumpEventQueue();

        expect(notifier.state, isA<ShelfTabLoading>());
      });

      test('deve voltar a carregar quando o stream acaba', () async {
        await signInAs(ana);
        await emitPage(page([1]));

        shelf.endShelf();
        await pumpEventQueue();

        expect(notifier.state, isA<ShelfTabLoading>());
      });
    });

    group('mais filmes', () {
      Future<void> showFirstPage() async {
        await signInAs(ana);
        await emitPage(page([1], hasMore: true));
      }

      test('deve assinar com o limite maior', () async {
        await showFirstPage();

        notifier.loadMore();
        await pumpEventQueue();

        expect(shelf.shelfCalls.last.limit, ShelfTabNotifier.pageSize * 2);
      });

      test('deve manter os filmes enquanto carrega mais', () async {
        await showFirstPage();

        notifier.loadMore();
        await pumpEventQueue();

        expect(ready().titles, hasLength(1));
      });

      test('deve mostrar que carrega mais', () async {
        await showFirstPage();

        notifier.loadMore();
        await pumpEventQueue();

        expect(ready().nextPage, isA<NextPageLoading>());
      });

      test('deve parar de carregar mais quando a página nova chega', () async {
        await showFirstPage();
        notifier.loadMore();
        await pumpEventQueue();

        await emitPage(page([1, 2]));

        expect(ready().nextPage, isA<NextPageIdle>());
      });

      test('não deve pedir o mesmo limite duas vezes', () async {
        await showFirstPage();

        notifier
          ..loadMore()
          ..loadMore();
        await pumpEventQueue();

        expect(shelf.shelfCalls, hasLength(2));
      });

      test('não deve pedir mais quando acabou', () async {
        await signInAs(ana);
        await emitPage(page([1]));

        notifier.loadMore();
        await pumpEventQueue();

        expect(shelf.shelfCalls, hasLength(1));
      });

      test('deve parar de ouvir o limite anterior', () async {
        await showFirstPage();

        notifier.loadMore();
        await pumpEventQueue();

        expect(shelf.activeShelves, 1);
      });

      test('deve assinar de novo o limite maior no tentar de novo', () async {
        await showFirstPage();
        notifier.loadMore();
        await pumpEventQueue();
        await emitError(const NetworkFailure());

        notifier.retry();
        await pumpEventQueue();

        expect(shelf.shelfCalls.last.limit, ShelfTabNotifier.pageSize * 2);
      });

      test('não deve pedir mais com o erro no rodapé', () async {
        await showFirstPage();
        await emitError(const RateLimitFailure());

        notifier.loadMore();
        await pumpEventQueue();

        expect(shelf.shelfCalls, hasLength(1));
      });

      test('deve parar no teto de filmes por aba', () async {
        await signInAs(ana);
        for (
          var limit = ShelfTabNotifier.pageSize;
          limit < ShelfTabNotifier.maxLimit;
          limit += ShelfTabNotifier.pageSize
        ) {
          await emitPage(page([1], hasMore: true));
          notifier.loadMore();
          await pumpEventQueue();
        }
        await emitPage(page([1], hasMore: true));

        notifier.loadMore();
        await pumpEventQueue();

        expect(shelf.shelfCalls.last.limit, ShelfTabNotifier.maxLimit);
      });

      test('deve dizer que chegou ao teto quando ainda há mais', () async {
        await signInAs(ana);
        for (
          var limit = ShelfTabNotifier.pageSize;
          limit < ShelfTabNotifier.maxLimit;
          limit += ShelfTabNotifier.pageSize
        ) {
          await emitPage(page([1], hasMore: true));
          notifier.loadMore();
          await pumpEventQueue();
        }

        await emitPage(page([1], hasMore: true));

        expect(ready().capped, isTrue);
      });

      test('não deve dizer que chegou ao teto antes dele', () async {
        await showFirstPage();

        expect(ready().capped, isFalse);
      });

      test('deve tirar o erro do rodapé no tentar de novo', () async {
        await showFirstPage();
        await emitError(const NetworkFailure());

        notifier.retry();
        await pumpEventQueue();

        expect(ready().nextPage, isNot(isA<NextPageFailed>()));
      });
    });

    group('cópia vencida', () {
      test('deve renovar a cópia vencida da página', () async {
        await signInAs(ana);

        await emitPage(
          ShelfPage(
            titles: [movie(7, cachedAt: now.subtract(ShelfTitle.copyMaxAge))],
            hasMore: false,
          ),
        );

        expect(shelf.renewedCopies.single.titleId, 7);
      });

      test('não deve renovar a cópia dentro do prazo', () async {
        await signInAs(ana);

        await emitPage(page([7]));

        expect(source.requestedIds, isEmpty);
      });

      test('não deve regravar a cópia depois que o stream acaba', () async {
        final pending = _PendingCopySource();
        source = pending;
        final local = newNotifier();
        addTearDown(local.dispose);
        await signInAs(ana);
        shelf.emitShelf(
          ShelfPage(
            titles: [movie(7, cachedAt: now.subtract(ShelfTitle.copyMaxAge))],
            hasMore: false,
          ),
        );
        await pumpEventQueue();

        shelf.endShelf();
        await pumpEventQueue();
        pending.answer();
        await pumpEventQueue();

        expect(shelf.renewedCopies, isEmpty);
      });

      test('deve trocar a renovação quando a conta muda', () async {
        await signInAs(ana);
        await signInAs(bia);

        expect(renewers, hasLength(2));
      });
    });

    group('filtro pela nota', () {
      test('deve assinar pela nota desde o primeiro limite', () async {
        await signInAs(ana);
        await emitPage(page([1], hasMore: true));
        notifier
          ..loadMore()
          ..showRatedFrom(Rating(8));

        expect(shelf.ratedCalls, [
          (minimum: Rating(8), limit: ShelfTabNotifier.pageSize),
        ]);
      });

      test('deve tirar da tela os títulos de antes', () async {
        await signInAs(ana);
        await emitPage(page([1]));

        notifier.showRatedFrom(Rating(8));

        expect(notifier.state, isA<ShelfTabLoading>());
      });

      test('deve parar de ouvir a aba inteira', () async {
        await signInAs(ana);

        notifier.showRatedFrom(Rating(8));
        await pumpEventQueue();

        expect(shelf.activeShelves, 1);
      });

      test('a mesma nota não deve assinar de novo', () async {
        await signInAs(ana);

        notifier
          ..showRatedFrom(Rating(8))
          ..showRatedFrom(Rating(8));

        expect(shelf.ratedCalls, hasLength(1));
      });

      test('sem nota, deve voltar à aba inteira', () async {
        await signInAs(ana);
        notifier
          ..showRatedFrom(Rating(8))
          ..showRatedFrom(null);

        expect((shelf.shelfCalls.length, notifier.minimumRating), (2, null));
      });

      test('outra conta deve começar sem o filtro', () async {
        await signInAs(ana);
        notifier.showRatedFrom(Rating(8));

        await signInAs(bia);

        expect((shelf.shelfCalls.length, notifier.minimumRating), (2, null));
      });

      test('sem conta, só deve guardar a escolha', () {
        notifier.showRatedFrom(Rating(8));

        expect(
          (shelf.ratedCalls.length, notifier.state.runtimeType),
          (0, ShelfTabLoading),
        );
      });
    });

    test('deve parar de ouvir a aba no dispose', () async {
      final local = newNotifier();
      await signInAs(ana);

      local.dispose();
      await pumpEventQueue();

      expect(shelf.activeShelves, 1);
    });
  });
}
