import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/explore/title_filter.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/my_streamings_notifier.dart';

/// Liga e desliga o filtro pelos serviços que a pessoa assina. Na primeira
/// vez, abre a escolha deles; depois, ela se abre em "Trocar serviços"
/// (override `buscar.md`).
class MyStreamingsChip extends StatefulWidget {
  const MyStreamingsChip({
    required this.filter,
    required this.onChanged,
    required this.onChoose,
    super.key,
  });

  final TitleFilter filter;
  final ValueChanged<TitleFilter> onChanged;

  /// Abre a escolha dos serviços e termina quando a pessoa volta.
  final Future<void> Function() onChoose;

  @override
  State<MyStreamingsChip> createState() => _MyStreamingsChipState();
}

class _MyStreamingsChipState extends State<MyStreamingsChip> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A escolha pode mudar no Perfil com a grade filtrada na outra aba. Com a
    // aba escondida, a atualização espera a volta: cada marca seria um pedido
    // ao TMDB.
    Provider.of<MyStreamingsNotifier>(context);
    if (!TickerMode.valuesOf(context).enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshFilter());
  }

  void _refreshFilter() {
    if (!mounted || widget.filter.streamings.isEmpty) return;
    final updated = _filterWithMine();
    if (updated != widget.filter) widget.onChanged(updated);
  }

  TitleFilter _filterWithMine() =>
      widget.filter.withStreamings(context.read<MyStreamingsNotifier>().chosen);

  Future<void> _toggle() async {
    if (widget.filter.streamings.isNotEmpty) {
      widget.onChanged(widget.filter.withStreamings(const {}));
      return;
    }
    if (context.read<MyStreamingsNotifier>().chosen.isEmpty) {
      await widget.onChoose();
      if (!mounted) return;
    }
    final updated = _filterWithMine();
    if (updated != widget.filter) widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final isOn = widget.filter.streamings.isNotEmpty;
    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      children: [
        FilterChip(
          label: Text(l10n.streamingsTitle),
          selected: isOn,
          onSelected: (_) => unawaited(_toggle()),
        ),
        // A volta não pede nada aqui: o filtro já acompanha a escolha.
        if (isOn)
          ActionChip(
            avatar: const Icon(Icons.edit_outlined),
            label: Text(l10n.streamingsChange),
            onPressed: () => unawaited(widget.onChoose()),
          ),
      ],
    );
  }
}
