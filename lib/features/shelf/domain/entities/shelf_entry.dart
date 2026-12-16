import 'shelf_title.dart';

/// Se um filme ou uma série está na Estante. É estado explícito, e não `ShelfTitle?`,
/// para a UI tratar os dois casos com `switch` exaustivo (CLAUDE.md).
sealed class ShelfEntry {
  const ShelfEntry();
}

/// Sem nenhuma marca nem lista: não há documento.
final class NotOnShelf extends ShelfEntry {
  const NotOnShelf();

  // Igual por tipo, para o `distinct()` do stream (como o `SignedOut`).
  @override
  bool operator ==(Object other) => other is NotOnShelf;

  @override
  int get hashCode => (NotOnShelf).hashCode;
}

final class OnShelf extends ShelfEntry {
  const OnShelf(this.title);

  final ShelfTitle title;

  @override
  bool operator ==(Object other) => other is OnShelf && other.title == title;

  @override
  int get hashCode => title.hashCode;
}
