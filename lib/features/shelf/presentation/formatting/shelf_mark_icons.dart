import 'package:flutter/material.dart';

import '../../domain/entities/shelf_mark.dart';

/// O ícone de cada marca: o mesmo nos botões dos Detalhes e nas abas da
/// Estante, para um lembrar o outro.
extension ShelfMarkIcons on ShelfMark {
  IconData get outlinedIcon => switch (this) {
    ShelfMark.watched => Icons.check_circle_outline,
    ShelfMark.watchlist => Icons.bookmark_border,
    ShelfMark.favorite => Icons.favorite_border,
  };

  IconData get filledIcon => switch (this) {
    ShelfMark.watched => Icons.check_circle,
    ShelfMark.watchlist => Icons.bookmark,
    ShelfMark.favorite => Icons.favorite,
  };
}
