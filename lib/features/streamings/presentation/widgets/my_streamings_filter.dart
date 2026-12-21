import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/explore/title_filter.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/my_streamings_notifier.dart';

/// Liga e desliga o filtro pelos serviços que a pessoa assina. Na primeira
/// vez, abre a escolha deles; depois, ela se abre em "Trocar serviços"
/// (override `buscar.md`).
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

  /// Recebe os chips soltos, para quebrarem de linha junto com os outros
  /// filtros da tela.
  final Widget Function(List<Widget> chips) builder;

  @override
  State<MyStreamingsFilter> createState() => _MyStreamingsFilterState();
}

class _MyStreamingsFilterState extends State<MyStreamingsFilter> {
  final _filterFocus = FocusNode();
  final _changeFocus = FocusNode();

  @override
  void dispose() {
    _filterFocus.dispose();
    _changeFocus.dispose();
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

  Future<void> _change() async {
    final hadFocus = _changeFocus.hasFocus;
    await widget.onChoose();
    if (!mounted || !hadFocus) return;
    // Sem serviço nenhum, o botão some e levaria o foco junto.
    if (context.read<MyStreamingsNotifier>().chosen.isEmpty) {
      _filterFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasChosen = context.select(
      (MyStreamingsNotifier mine) => mine.chosen.isNotEmpty,
    );
    return widget.builder([
      FilterChip(
        focusNode: _filterFocus,
        label: Text(l10n.streamingsTitle),
        selected: widget.filter.streamings.isNotEmpty,
        onSelected: (_) => unawaited(_toggle()),
      ),
      // Também com o filtro desligado: ligar só para trocar os serviços
      // sortearia outro título.
      if (hasChosen)
        ActionChip(
          focusNode: _changeFocus,
          avatar: const Icon(Icons.edit_outlined),
          label: Text(l10n.streamingsChange),
          onPressed: () => unawaited(_change()),
        ),
    ]);
  }
}
