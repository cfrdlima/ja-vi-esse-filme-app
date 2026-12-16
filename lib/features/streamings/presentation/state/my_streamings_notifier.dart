import 'package:flutter/foundation.dart';

import '../../domain/repositories/my_streamings_repository.dart';

/// Os serviços que a pessoa assina, um estado só para o app inteiro.
class MyStreamingsNotifier extends ChangeNotifier {
  MyStreamingsNotifier({required this._repository});

  final MyStreamingsRepository _repository;

  Set<int> _chosen = const {};
  Set<int> get chosen => _chosen;

  /// O que o aparelho já guardou.
  Set<int> _saved = const {};

  Future<void> _loaded = Future.value();

  /// As gravações em fila: duas ao mesmo tempo poderiam terminar fora de ordem.
  Future<void> _lastSave = Future.value();
  int _pendingSaves = 0;

  bool _disposed = false;

  Future<void> load() => _loaded = _load();

  Future<void> _load() async {
    try {
      _saved = await _repository.load();
      _emit(_saved);
    } on Exception {
      // Sem a escolha guardada, a pessoa marca de novo; não é motivo para
      // derrubar a abertura do app.
    }
  }

  /// Marca ou desmarca o serviço [id]. Devolve `false` quando o aparelho não
  /// guardou, e a marca volta ao que era.
  Future<bool> toggle(int id) async {
    // Um toque antes da leitura terminar seria apagado por ela.
    await _loaded;
    final marked = !_chosen.contains(id);
    _emit(_with(_chosen, id, marked: marked));
    _pendingSaves++;
    final save = _lastSave.then((_) => _save(id, marked: marked));
    _lastSave = save;
    return save;
  }

  /// Cada gravação leva um serviço só, para a falha de uma não levar junto o
  /// toque seguinte.
  Future<bool> _save(int id, {required bool marked}) async {
    final target = _with(_saved, id, marked: marked);
    try {
      await _repository.save(target);
      _saved = target;
      return true;
    } on Exception {
      return false;
    } finally {
      _pendingSaves--;
      // Com a fila vazia, a tela mostra o que o aparelho guardou mesmo.
      if (_pendingSaves == 0) _emit(_saved);
    }
  }

  static Set<int> _with(Set<int> ids, int id, {required bool marked}) =>
      marked ? ids.union({id}) : ids.difference({id});

  void _emit(Set<int> chosen) {
    if (_disposed) return;
    _chosen = Set.unmodifiable(chosen);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
