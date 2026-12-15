import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme_tokens.dart';

/// Chips que quebram linha com fonte grande, em vez de cortar o rótulo
/// (`ui-ux-pro-max`, "Chip Collection Reflow").
class CategorySelector<C> extends StatelessWidget {
  const CategorySelector({
    required this.categories,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });

  final List<C> categories;
  final C selected;
  final String Function(C category) labelOf;
  final ValueChanged<C> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.sm, spacing.md, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            for (final category in categories)
              ChoiceChip(
                label: Text(labelOf(category)),
                selected: category == selected,
                onSelected: (_) => onSelected(category),
              ),
          ],
        ),
      ),
    );
  }
}
