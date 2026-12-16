import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/media/media_kind.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/shelf_mark.dart';
import '../formatting/shelf_mark_icons.dart';

/// As abas da Estante, com ícone e nome (override `estante.md`). Dividem a
/// largura da tela, para nenhuma ficar escondida; só rolam quando a fonte do
/// aparelho é grande demais para os nomes caberem inteiros.
class ShelfTabBar extends StatelessWidget {
  const ShelfTabBar({required this.kind, super.key});

  /// As listas são só de filmes (decisão 026).
  final MediaKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final tabs = [
      for (final mark in ShelfMark.values)
        (icon: mark.outlinedIcon, label: shelfTabLabel(l10n, mark)),
      if (kind == MediaKind.movies)
        (icon: Icons.list, label: l10n.shelfTabLists),
    ];
    final labelStyle = theme.textTheme.titleSmall;
    final fixedPadding = EdgeInsets.symmetric(horizontal: spacing.xs);
    return LayoutBuilder(
      builder: (context, constraints) {
        final widest = tabs
            .map((tab) => _widthOf(context, tab.label, labelStyle))
            .reduce(math.max);
        final fits =
            widest + fixedPadding.horizontal <=
            constraints.maxWidth / tabs.length;
        return TabBar(
          isScrollable: !fits,
          tabAlignment: fits ? TabAlignment.fill : TabAlignment.start,
          labelPadding: fits ? fixedPadding : null,
          labelStyle: labelStyle,
          tabs: [
            for (final tab in tabs) Tab(icon: Icon(tab.icon), text: tab.label),
          ],
        );
      },
    );
  }

  static double _widthOf(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        // O `Text` engrossa a letra sozinho com o "texto em negrito" do
        // Android; medida sem isso, a aba cortaria o nome.
        style: MediaQuery.boldTextOf(context)
            ? (style ?? const TextStyle()).copyWith(fontWeight: FontWeight.bold)
            : style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

/// O rótulo de cada aba, na ordem da fileira de marcas dos Detalhes.
String shelfTabLabel(AppLocalizations l10n, ShelfMark mark) => switch (mark) {
  ShelfMark.watched => l10n.shelfTabWatched,
  ShelfMark.watchlist => l10n.shelfTabWatchlist,
  ShelfMark.favorite => l10n.shelfTabFavorite,
};
