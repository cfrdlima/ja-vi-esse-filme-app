import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';

/// Fileira horizontal sem altura fixa, para o elenco, a saga e os
/// recomendados: são poucos cartões, e a altura acompanha a fonte grande
/// (override `detalhes.md`).
class CardRow extends StatelessWidget {
  const CardRow({required this.cards, super.key});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.sm,
        children: cards,
      ),
    );
  }
}
