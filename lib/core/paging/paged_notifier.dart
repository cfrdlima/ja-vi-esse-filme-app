import 'package:flutter/foundation.dart';

import '../error/failures.dart';
import 'paged_result.dart';
import 'paged_state.dart';

/// Uma lista paginada do TMDB. A subclasse diz de onde vem cada página
/// ([fetchPage]); a paginação, os repetidos e as falhas ficam aqui.
abstract class PagedNotifier<T> extends ChangeNotifier {
  PagedState<T> _state = const PagedLoading();
  PagedState<T> get state => _state;

  bool _loadingFirstPage = false;
  bool _disposed = false;

  /// Muda a cada [load]; uma resposta de [loadMore] de uma geração anterior
  /// chega atrasada e é descartada, para não sobrescrever a lista nova.
  int _generation = 0;

  /// Carrega a primeira página. Serve também para "tentar de novo".
  Future<void> load() async {
    // Uma lista descartada (termo trocado na Buscar) não pede mais nada, nem
    // pela rolagem da grade que ainda está saindo da tela.
    if (_disposed || _loadingFirstPage) return;
    _loadingFirstPage = true;
    final generation = ++_generation;
    _emit(const PagedLoading());
    try {
      final page = await _fetch(1);
      if (generation != _generation) return;
      final items = _withoutRepeated(const [], page.items);
      _emit(
        items.isEmpty
            ? const PagedEmpty()
            : PagedLoaded<T>(items: items, page: 1, hasMore: page.hasMore),
      );
    } on Failure catch (failure) {
      if (generation == _generation) _emit(PagedError<T>(failure));
    } finally {
      // Um [restart] no meio já tem o próprio pedido da primeira página.
      if (generation == _generation) _loadingFirstPage = false;
    }
  }

  /// Começa a lista de novo mesmo com a primeira página a caminho, porque o
  /// que ela pede mudou.
  @protected
  Future<void> restart() {
    _loadingFirstPage = false;
    return load();
  }

  /// Pedido da rolagem. Não faz nada sem lista, na última página, com um
  /// pedido em andamento ou depois de uma falha: aí só [retryNextPage] tenta
  /// de novo, para a rolagem não martelar o TMDB (ex.: num 429).
  Future<void> loadMore() async {
    final current = _state;
    if (current is PagedLoaded<T> &&
        current.hasMore &&
        current.nextPage is NextPageIdle) {
      await _fetchNextPage(current);
    }
  }

  /// "Tentar de novo" do rodapé, depois de a próxima página falhar.
  Future<void> retryNextPage() async {
    final current = _state;
    if (current is PagedLoaded<T> && current.nextPage is NextPageFailed) {
      await _fetchNextPage(current);
    }
  }

  Future<void> _fetchNextPage(PagedLoaded<T> current) async {
    if (_disposed) return;
    final generation = _generation;
    final nextPage = current.page + 1;
    _emit(current.withNextPage(const NextPageLoading()));
    try {
      final page = await _fetch(nextPage);
      if (generation != _generation) return;
      _emit(
        PagedLoaded<T>(
          items: _withoutRepeated(current.items, page.items),
          // A página pedida, e não a que a resposta diz, para o avanço não
          // depender do eco do servidor.
          page: nextPage,
          hasMore: page.hasMore,
        ),
      );
    } on Failure catch (failure) {
      if (generation == _generation) {
        _emit(current.withNextPage(NextPageFailed(failure)));
      }
    }
  }

  /// O id do [item] no TMDB, que tira os repetidos entre as páginas.
  @protected
  int idOf(T item);

  /// Pede a [page] (começa em 1) ao repositório.
  @protected
  Future<PagedResult<T>> fetchPage(int page);

  /// O `TmdbClient` só lança [Failure]; qualquer outra exceção vira falha
  /// inesperada, para a tela não ficar carregando para sempre. `Error` (bug)
  /// continua subindo de propósito.
  Future<PagedResult<T>> _fetch(int page) async {
    try {
      return await fetchPage(page);
    } on Failure {
      rethrow;
    } on Exception {
      throw const UnexpectedFailure('exceção fora das falhas tipadas');
    }
  }

  // A ordem das listas (popularidade, nota) muda entre pedidos, e o TMDB
  // pode repetir um item, até na mesma página; repetido quebraria as chaves
  // da grade.
  List<T> _withoutRepeated(List<T> current, List<T> incoming) {
    final known = {for (final item in current) idOf(item)};
    return [...current, ...incoming.where((item) => known.add(idOf(item)))];
  }

  void _emit(PagedState<T> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
