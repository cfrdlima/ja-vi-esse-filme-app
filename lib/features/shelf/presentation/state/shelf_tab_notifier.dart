import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/paging/paged_state.dart';
import '../../../auth/domain/entities/auth_state.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/shelf_page.dart';
import '../../domain/entities/shelf_title.dart';
import '../../domain/usecases/expired_copy_renewer.dart';
import 'shelf_tab_state.dart';

/// Uma grade da Estante: os filmes de uma aba (o `watchShelf` de uma marca)
/// ou de uma lista personalizada (o `watchList`, decisão 019), o mais
/// recente primeiro. Segue a página da conta logada e assina de novo quando
/// a conta muda, como o `ShelfMarksNotifier`.
///
/// Para mostrar mais filmes, assina de novo com o limite maior
/// (`pageSize` a mais por vez): a lista inteira continua ao vivo.
class ShelfTabNotifier extends ChangeNotifier {
  ShelfTabNotifier({
    required this._watchPage,
    required Stream<AuthState> account,
    required this._newRenewer,
    this._watchRated,
  }) {
    // O erro da conta aparece no login; sem conta lida, a aba convida a
    // entrar.
    _accountSubscription = account.listen(
      _onAccount,
      onError: (Object _) => _onAccount(const SignedOut()),
    );
  }

  /// Quantos filmes cada passo da paginação acrescenta.
  static const pageSize = 20;

  /// O maior limite: cada passo relê a aba inteira no Firestore, e o custo
  /// cresce com o quadrado dos filmes mostrados (decisão 014).
  static const maxLimit = 200;

  /// A página até o limite pedido, ao vivo.
  final Stream<ShelfPage> Function(int limit) _watchPage;

  /// A página a partir de uma nota pessoal. Só a aba Já vi tem.
  final Stream<ShelfPage> Function(Rating minimum, int limit)? _watchRated;

  Rating? _minimumRating;

  /// A nota do filtro; nula mostra tudo.
  Rating? get minimumRating => _minimumRating;

  /// Se a aba inteira tinha títulos na última vez que chegou: sem nenhum, não
  /// há o que filtrar.
  bool _hasTitlesToFilter = false;
  bool get hasTitlesToFilter => _hasTitlesToFilter;

  /// Uma renovação por conta: o que uma conta já pediu não vale para outra.
  final ExpiredCopyRenewer Function() _newRenewer;
  ExpiredCopyRenewer? _renewer;

  late final StreamSubscription<AuthState> _accountSubscription;
  StreamSubscription<ShelfPage>? _shelfSubscription;

  /// O `uid` do stream aberto; nulo sem ninguém logado.
  String? _uid;
  int _limit = pageSize;

  /// Os últimos filmes mostrados, para manter a tela enquanto o limite
  /// maior não chega e quando um erro chega depois deles.
  List<ShelfTitle>? _titles;
  bool _hasMore = false;
  bool _disposed = false;

  ShelfTabState _state = const ShelfTabLoading();
  ShelfTabState get state => _state;

  /// Pede mais filmes quando há mais e o pedido anterior já chegou.
  void loadMore() {
    if (_state case ShelfTabReady(
      hasMore: true,
      nextPage: NextPageIdle(),
    ) when _limit < maxLimit) {
      _limit += pageSize;
      _subscribe();
    }
  }

  /// Mostra só os títulos com nota de [minimum] para cima, a maior primeiro.
  /// Nulo volta a mostrar a aba inteira.
  void showRatedFrom(Rating? minimum) {
    if (minimum == _minimumRating) return;
    _minimumRating = minimum;
    _limit = pageSize;
    _titles = null;
    _hasMore = false;
    if (_uid != null) _subscribe();
  }

  /// Assina de novo com o mesmo limite, depois de um erro.
  void retry() {
    if (_uid != null) _subscribe();
  }

  void _onAccount(AuthState account) {
    switch (account) {
      case SignedIn(:final user) when user.uid == _uid:
        return;
      case SignedIn(:final user):
        _reset();
        _uid = user.uid;
        _renewer = _newRenewer();
        _subscribe();
      case SignedOut():
        _reset();
        _emit(const ShelfTabSignedOut());
    }
  }

  void _reset() {
    unawaited(_shelfSubscription?.cancel());
    _shelfSubscription = null;
    _renewer?.dispose();
    _renewer = null;
    _uid = null;
    _minimumRating = null;
    _hasTitlesToFilter = false;
    _limit = pageSize;
    _titles = null;
    _hasMore = false;
  }

  void _subscribe() {
    unawaited(_shelfSubscription?.cancel());
    _emit(switch (_titles) {
      final List<ShelfTitle> titles when titles.isNotEmpty => ShelfTabReady(
        titles: titles,
        hasMore: _hasMore,
        nextPage: const NextPageLoading(),
      ),
      _ => const ShelfTabLoading(),
    });
    final page = switch ((_minimumRating, _watchRated)) {
      (final minimum?, final watchRated?) => watchRated(minimum, _limit),
      _ => _watchPage(_limit),
    };
    _shelfSubscription = page.listen(
      _onPage,
      onError: _onError,
      onDone: _onDone,
    );
  }

  void _onPage(ShelfPage page) {
    _titles = page.titles;
    _hasMore = page.hasMore;
    if (_minimumRating == null) _hasTitlesToFilter = page.titles.isNotEmpty;
    _renewer?.renew(page.titles);
    _emit(
      page.titles.isEmpty && !page.hasMore
          ? const ShelfTabEmpty()
          : ShelfTabReady(
              titles: page.titles,
              hasMore: page.hasMore,
              capped: page.hasMore && _limit >= maxLimit,
            ),
    );
  }

  void _onError(Object error) {
    final failure = error is Failure
        ? error
        : const UnexpectedFailure('erro fora da Estante na aba');
    // Sem filmes na tela, o erro ocupa a aba, com o "tentar de novo".
    _emit(switch (_titles) {
      final List<ShelfTitle> titles when titles.isNotEmpty => ShelfTabReady(
        titles: titles,
        hasMore: _hasMore,
        nextPage: NextPageFailed(failure),
      ),
      _ => ShelfTabError(failure),
    });
  }

  // O stream só acaba no logout, que fecha a Estante antes de a conta sair
  // (decisão 010). A aba não mostra a conta que está saindo.
  void _onDone() {
    _shelfSubscription = null;
    // Uma cópia que chegue do TMDB agora seria gravada depois do
    // `closeStreams()`, no cache que o logout vai limpar.
    _renewer?.dispose();
    _renewer = null;
    _titles = null;
    _hasMore = false;
    _hasTitlesToFilter = false;
    _emit(const ShelfTabLoading());
  }

  void _emit(ShelfTabState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_accountSubscription.cancel());
    _reset();
    super.dispose();
  }
}
