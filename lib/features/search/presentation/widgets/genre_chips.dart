import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../l10n/app_localizations.dart';

/// "Ou escolha um gênero", no inicial da Buscar (override `buscar.md`).
class GenreChips<G> extends StatelessWidget {
  const GenreChips({
    required this.genres,
    required this.labelOf,
    required this.onSelected,
    required this.onAllSelected,
    super.key,
  });

  final List<G> genres;
  final String Function(G genre) labelOf;
  final ValueChanged<G> onSelected;

  /// "Todos os gêneros", o primeiro chip.
  final VoidCallback onAllSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(text: l10n.genresTitle),
        SizedBox(height: spacing.sm),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            ActionChip(label: Text(l10n.genresAll), onPressed: onAllSelected),
            for (final genre in genres)
              ActionChip(
                label: Text(labelOf(genre)),
                onPressed: () => onSelected(genre),
              ),
          ],
        ),
      ],
    );
  }
}
