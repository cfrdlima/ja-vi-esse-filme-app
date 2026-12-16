import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';

/// Um filtro num chip: o toque abre uma folha com as opções, e a escolha vale
/// na hora (override `buscar.md`).
class FilterChipMenu<T extends Object> extends StatelessWidget {
  const FilterChipMenu({
    required this.title,
    required this.anyLabel,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.focusNode,
    super.key,
  });

  /// O nome do filtro, no chip sem escolha e no alto da folha.
  final String title;

  /// A opção que tira o filtro.
  final String anyLabel;

  final List<T> options;
  final T? selected;
  final String Function(T option) labelOf;

  /// Recebe `null` quando a pessoa tira o filtro.
  final ValueChanged<T?> onSelected;

  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final selected = this.selected;
    return FilterChip(
      focusNode: focusNode,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: selected == null
                ? Text(title)
                : Text(
                    labelOf(selected),
                    semanticsLabel: '$title: ${labelOf(selected)}',
                  ),
          ),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
      selected: selected != null,
      onSelected: (_) => unawaited(_choose(context)),
    );
  }

  Future<void> _choose(BuildContext context) async {
    // O registro separa "qualquer um" de "fechou sem escolher".
    final choice = await showModalBottomSheet<(T?,)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final theme = Theme.of(context);
        final spacing = theme.extension<AppThemeTokens>()!.spacing;
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: spacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: spacing.md),
                  child: Text(title, style: theme.textTheme.titleLarge),
                ),
                SizedBox(height: spacing.sm),
                for (final option in [null, ...options])
                  ListTile(
                    title: Text(option == null ? anyLabel : labelOf(option)),
                    selected: option == selected,
                    trailing: option == selected
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.pop(context, (option,)),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (choice != null) onSelected(choice.$1);
  }
}
