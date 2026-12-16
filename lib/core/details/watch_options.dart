/// Serviço em que um título está disponível, como a Netflix.
final class WatchProvider {
  const WatchProvider({required this.id, required this.name, this.logoPath});

  final int id;
  final String name;

  /// Caminho do logo no TMDB, ou `null` quando não há logo.
  final String? logoPath;
}

/// Onde assistir a um título no Brasil, pelo que a pessoa paga. Cada grupo
/// mantém a ordem recebida e mostra cada serviço uma vez só.
final class WatchOptions {
  WatchOptions({
    List<WatchProvider> subscription = const [],
    List<WatchProvider> free = const [],
    List<WatchProvider> rentOrBuy = const [],
  }) : subscription = _distinct(subscription),
       free = _distinct(free),
       rentOrBuy = _distinct(rentOrBuy);

  final List<WatchProvider> subscription;

  /// De graça, com ou sem anúncios.
  final List<WatchProvider> free;
  final List<WatchProvider> rentOrBuy;

  bool get isEmpty =>
      subscription.isEmpty && free.isEmpty && rentOrBuy.isEmpty;

  static List<WatchProvider> _distinct(List<WatchProvider> providers) {
    final seen = <int>{};
    return List.unmodifiable(
      providers.where((provider) => seen.add(provider.id)),
    );
  }
}
