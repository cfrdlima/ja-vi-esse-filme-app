import 'package:flutter/material.dart';

import '../theme/app_sizes.dart';
import '../theme/app_theme_tokens.dart';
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
    final tokens = theme.extension<AppThemeTokens>()!;
    return Semantics(
      label: title,
      button: true,
      // O `excludeSemantics` tira a ação do InkWell da árvore; ela é repetida
      // aqui para o leitor de tela poder tocar.
      onTap: onTap,
      excludeSemantics: true,
      child: SizedBox(
        width: textScaledWidth(context, AppSizes.recommendedPosterWidth),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                poster,
                SizedBox(height: tokens.spacing.xs),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            // O ripple fica por cima: por baixo, a imagem o esconderia.
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(tokens.radii.md),
                  onTap: onTap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
