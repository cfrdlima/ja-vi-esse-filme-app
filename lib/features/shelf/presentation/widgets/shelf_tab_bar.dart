import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/media/media_kind.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/shelf_mark.dart';
import '../formatting/shelf_mark_icons.dart';

/// As abas da Estante, com ícone e nome (override `estante.md`). Dividem a
/// largura da tela e nunca rolam, para nenhuma ficar escondida: o nome cresce
/// com a fonte do aparelho só até onde cabe inteiro.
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
    final labelStyle = theme.textTheme.titleSmall!;
    final padding = EdgeInsets.symmetric(horizontal: spacing.xs);
    return LayoutBuilder(
      builder: (context, constraints) {
        final available =
            constraints.maxWidth / tabs.length - padding.horizontal;
        final labels = [for (final tab in tabs) tab.label];
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: _fittingScaler(context, labels, labelStyle, available),
          ),
          child: TabBar(
            labelPadding: padding,
            labelStyle: labelStyle,
            tabs: [
              for (final tab in tabs)
                Tab(icon: Icon(tab.icon), text: tab.label),
            ],
          ),
        );
      },
    );
  }

  /// A fonte do aparelho ou, se com ela o nome mais largo não couber em
  /// [available], a maior com que ele cabe.
  static TextScaler _fittingScaler(
    BuildContext context,
    List<String> labels,
    TextStyle style,
    double available,
  ) {
    double widest(TextScaler scaler) => labels
        .map((label) => _widthOf(context, label, style, scaler))
        .reduce(math.max);

    final system = MediaQuery.textScalerOf(context);
    if (widest(system) <= available) return system;
    // Um dp de folga, porque a largura do texto não cresce exatamente em
    // linha reta com o tamanho da letra.
    final scale = (available - 1) / widest(TextScaler.noScaling);
    return TextScaler.linear(math.max(scale, 0));
  }

  static double _widthOf(
    BuildContext context,
    String text,
    TextStyle style,
    TextScaler scaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        // O `Text` engrossa a letra sozinho com o "texto em negrito" do
        // Android; medida sem isso, a aba cortaria o nome.
        style: MediaQuery.boldTextOf(context)
            ? style.copyWith(fontWeight: FontWeight.bold)
            : style,
      ),
      textDirection: Directionality.of(context),
      textScaler: scaler,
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
