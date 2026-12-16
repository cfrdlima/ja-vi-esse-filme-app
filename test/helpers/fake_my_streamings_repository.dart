import 'package:ja_vi_esse_filme/features/streamings/domain/repositories/my_streamings_repository.dart';

/// A escolha em memória. [failSaves] simula o aparelho sem conseguir gravar.
class FakeMyStreamingsRepository implements MyStreamingsRepository {
  FakeMyStreamingsRepository([this.saved = const {}]);

  Set<int> saved;
  bool failSaves = false;

  @override
  Future<Set<int>> load() async => saved;

  @override
  Future<void> save(Set<int> ids) async {
    if (failSaves) throw Exception('sem espaço');
    saved = ids;
  }
}
