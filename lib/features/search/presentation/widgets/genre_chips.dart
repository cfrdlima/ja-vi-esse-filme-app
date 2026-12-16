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
    super.key,
  });

  final List<G> genres;
  final String Function(G genre) labelOf;
  final ValueChanged<G> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(text: AppLocalizations.of(context).genresTitle),
        SizedBox(height: spacing.sm),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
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
