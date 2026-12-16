import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';

/// Fileira horizontal sem altura fixa, para o elenco, a saga e os
/// recomendados: a altura acompanha a fonte grande, e por isso os cartões são
/// montados todos de uma vez (override `detalhes.md`).
class CardRow extends StatefulWidget {
  const CardRow({required this.cards, this.initialOffset = 0, super.key});

  final List<Widget> cards;

  /// Onde a rolagem começa; passar do fim para no fim.
  final double initialOffset;

  @override
  State<CardRow> createState() => _CardRowState();
}

class _CardRowState extends State<CardRow> {
  late final _controller = ScrollController(
    initialScrollOffset: widget.initialOffset,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.sm,
        children: widget.cards,
      ),
    );
  }
}
