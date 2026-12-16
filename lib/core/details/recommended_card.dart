import 'package:flutter/material.dart';

import '../theme/app_sizes.dart';
import '../theme/app_theme_tokens.dart';
import 'card_button.dart';
import 'text_scaled_width.dart';

/// Um título de "Recomendados": o pôster e o nome, num botão só. O leitor de
/// tela lê só o [title] inteiro, mesmo quando ele aparece cortado.
class RecommendedCard extends StatelessWidget {
  const RecommendedCard({
    required this.title,
    required this.poster,
    required this.onTap,
    super.key,
  });

  /// O nome como aparece na tela, nunca vazio.
  final String title;
  final Widget poster;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    return CardButton(
      label: title,
      width: textScaledWidth(context, AppSizes.recommendedPosterWidth),
      onTap: onTap,
      children: [
        poster,
        SizedBox(height: spacing.xs),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}
