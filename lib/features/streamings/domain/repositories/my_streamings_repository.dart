/// Os ids dos serviços que a pessoa assina. A escolha é do aparelho, e não da
/// conta (decisão 028).
abstract interface class MyStreamingsRepository {
  Future<Set<int>> load();

  Future<void> save(Set<int> ids);
}
