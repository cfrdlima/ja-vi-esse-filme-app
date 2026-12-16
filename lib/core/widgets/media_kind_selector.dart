import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme_tokens.dart';

/// O que uma tela mostra: filmes e séries nunca se misturam (decisão 026).
enum MediaKind { movies, series }

/// "Filmes | Séries" na largura da tela, no topo do Descobrir e da Buscar (override
/// `descobrir.md`).
class MediaKindSelector extends StatelessWidget {
  const MediaKindSelector({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final MediaKind selected;
  final ValueChanged<MediaKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.sm, spacing.md, 0),
      child: SegmentedButton<MediaKind>(
        expandedInsets: EdgeInsets.zero,
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: MediaKind.movies,
            label: _KindLabel(
              icon: Icons.movie_outlined,
              text: l10n.mediaKindMovies,
            ),
          ),
          ButtonSegment(
            value: MediaKind.series,
            label: _KindLabel(
              icon: Icons.tv_outlined,
              text: l10n.mediaKindSeries,
            ),
          ),
        ],
        selected: {selected},
        onSelectionChanged: (selection) => onSelected(selection.single),
      ),
    );
  }
}

/// Ícone e texto dentro do `label`: com o `icon` do `ButtonSegment`, o Flutter
/// troca o respiro do tema por um fixo, e o botão fica com 48dp.
class _KindLabel extends StatelessWidget {
  const _KindLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon),
        SizedBox(width: spacing.sm),
        Flexible(child: Text(text)),
      ],
    );
  }
}
