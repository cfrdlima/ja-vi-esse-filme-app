import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../explore/title_filter.dart';
import 'filter_chip_menu.dart';

/// O filtro da duração de um filme.
class RuntimeFilterChip extends StatelessWidget {
  const RuntimeFilterChip({
    required this.filter,
    required this.onChanged,
    super.key,
  });

  final TitleFilter filter;
  final ValueChanged<TitleFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterChipMenu<MovieRuntime>(
      title: l10n.filterRuntime,
      anyLabel: l10n.filterRuntimeAny,
      options: MovieRuntime.values,
      selected: filter.runtime,
      labelOf: (runtime) => switch (runtime) {
        MovieRuntime.upTo90 => l10n.filterRuntimeUpTo90,
        MovieRuntime.upTo120 => l10n.filterRuntimeUpTo120,
        MovieRuntime.over120 => l10n.filterRuntimeOver120,
      },
      onSelected: (runtime) => onChanged(filter.withRuntime(runtime)),
    );
  }
}
