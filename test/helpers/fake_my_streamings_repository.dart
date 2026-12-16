import 'dart:async';

import 'package:ja_vi_esse_filme/features/streamings/domain/repositories/my_streamings_repository.dart';

/// A escolha em memória. [failSaves] simula o aparelho sem conseguir gravar, e
/// [holdSaves] deixa o teste decidir quando cada gravação termina.
class FakeMyStreamingsRepository implements MyStreamingsRepository {
  FakeMyStreamingsRepository([this.saved = const {}]);

  Set<int> saved;
  bool failSaves = false;
  bool holdSaves = false;

  /// Segura a leitura até o teste completá-la.
  Completer<void>? holdLoad;

  final _pending = <(Set<int>, Completer<void>)>[];

  @override
  Future<Set<int>> load() async {
    await holdLoad?.future;
    return saved;
  }

  @override
  Future<void> save(Set<int> ids) async {
    if (holdSaves) {
      final completer = Completer<void>();
      _pending.add((ids, completer));
      return completer.future;
    }
    if (failSaves) throw Exception('sem espaço');
    saved = ids;
  }

  void completeSave() {
    final (ids, completer) = _pending.removeAt(0);
    saved = ids;
    completer.complete();
  }

  void failSave() =>
      _pending.removeAt(0).$2.completeError(Exception('sem espaço'));
}
