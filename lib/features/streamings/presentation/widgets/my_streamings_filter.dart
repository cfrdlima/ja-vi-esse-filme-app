import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/explore/title_filter.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/my_streamings_notifier.dart';

/// O filtro pelos serviços que a pessoa assina. O toque sempre abre a escolha
/// deles, e a volta liga o filtro; o "x" desliga (override `buscar.md`).
class MyStreamingsFilter extends StatefulWidget {
  const MyStreamingsFilter({
    required this.filter,
    required this.onChanged,
    required this.onChoose,
    required this.builder,
    super.key,
  });

  final TitleFilter filter;
  final ValueChanged<TitleFilter> onChanged;

  /// Abre a escolha dos serviços e termina quando a pessoa volta.
  final Future<void> Function() onChoose;

  /// Recebe o chip solto, para quebrar de linha junto com os outros filtros da
  /// tela.
  final Widget Function(Widget chip) builder;

  @override
  State<MyStreamingsFilter> createState() => _MyStreamingsFilterState();
}

class _MyStreamingsFilterState extends State<MyStreamingsFilter> {
  final _chipFocus = FocusNode();
  bool _choosing = false;

  @override
  void dispose() {
    _chipFocus.dispose();
    super.dispose();
  }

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

  Future<void> _choose() async {
    // O segundo toque de um toque duplo voltaria na hora e ligaria o filtro
    // com os serviços de antes.
    if (_choosing) return;
    _choosing = true;
    try {
      await widget.onChoose();
    } finally {
      _choosing = false;
    }
    if (!mounted) return;
    final updated = _filterWithMine();
    if (updated != widget.filter) widget.onChanged(updated);
  }

  void _turnOff() {
    // O "x" some e levaria o foco junto.
    if (_chipFocus.hasFocus) _chipFocus.requestFocus();
    widget.onChanged(widget.filter.withStreamings(const {}));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isOn = widget.filter.streamings.isNotEmpty;
    return widget.builder(
      FilterChip(
        focusNode: _chipFocus,
        // Com o "x" e a fonte grande, o nome não cabe numa linha em 320dp.
        label: Text(l10n.streamingsTitle, maxLines: 2, softWrap: true),
        selected: isOn,
        onSelected: (_) => unawaited(_choose()),
        onDeleted: isOn ? _turnOff : null,
        deleteIcon: const Icon(Icons.close),
        deleteButtonTooltipMessage: l10n.streamingsTurnOff,
        // Sem isto, o "x" teria uns 26dp, e o dedo abriria a escolha.
        deleteIconBoxConstraints: const BoxConstraints(
          minWidth: AppSizes.minTouchTarget,
        ),
      ),
    );
  }
}
