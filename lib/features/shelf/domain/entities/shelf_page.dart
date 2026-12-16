import 'shelf_title.dart';

/// Os filmes ou as séries de uma aba da Estante até o limite pedido, a marca
/// mais recente primeiro.
final class ShelfPage {
  ShelfPage({required List<ShelfTitle> titles, required this.hasMore})
    : titles = List.unmodifiable(titles);

  final List<ShelfTitle> titles;

  /// Se um limite maior traria mais filmes.
  final bool hasMore;

  @override
  bool operator ==(Object other) =>
      other is ShelfPage &&
      other.hasMore == hasMore &&
      other.titles.length == titles.length &&
      titles.indexed.every((e) => other.titles[e.$1] == e.$2);

  @override
  int get hashCode => Object.hash(hasMore, Object.hashAll(titles));
}
