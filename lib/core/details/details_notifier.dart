import 'package:flutter/foundation.dart';

import '../error/failures.dart';
import 'details_state.dart';

/// Detalhes de um filme, de uma série ou de uma pessoa, carregados uma vez
/// por tela.
abstract class DetailsNotifier<D> extends ChangeNotifier {
  DetailsNotifier(this._id);

  /// Vem da URL: `null` quando o texto não é número.
  final int? _id;

  /// Busca os detalhes do [id], que já é válido.
  @protected
  Future<D> fetch(int id);

  DetailsState<D> _state = DetailsLoading<D>();
  DetailsState<D> get state => _state;

  bool _loading = false;
  bool _disposed = false;

  /// Carrega os detalhes. Serve também para "tentar de novo".
  Future<void> load() async {
    if (_disposed || _loading) return;
    final id = _id;
    // Um id que não é de título nenhum é endereço errado, e não bug: vai para
    // o "não encontrado" sem gastar pedido (o repositório recusaria).
    if (id == null || id < 1) {
      _emit(DetailsNotFound<D>());
      return;
    }
    _loading = true;
    _emit(DetailsLoading<D>());
    try {
      _emit(DetailsLoaded<D>(await fetch(id)));
    } on NotFoundFailure {
      _emit(DetailsNotFound<D>());
    } on Failure catch (failure) {
      _emit(DetailsError<D>(failure));
    } on Exception {
      // O `TmdbClient` só lança Failure; outra exceção não pode deixar a tela
      // carregando para sempre. `Error` (bug) continua subindo.
      _emit(
        DetailsError<D>(
          const UnexpectedFailure('exceção fora das falhas tipadas'),
        ),
      );
    } finally {
      _loading = false;
    }
  }

  void _emit(DetailsState<D> state) {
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
