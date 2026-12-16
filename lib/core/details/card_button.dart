import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';

/// O cartão de uma fileira dos Detalhes: a imagem e os textos num botão só,
/// que o leitor de tela lê pelo [label].
class CardButton extends StatelessWidget {
  const CardButton({
    required this.label,
    required this.width,
    required this.onTap,
    required this.children,
    super.key,
  });

  final String label;
  final double width;

  /// `null` quando o cartão só informa: ele deixa de ser um botão.
  final VoidCallback? onTap;

  /// De cima para baixo, alinhados à esquerda.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final radii = Theme.of(context).extension<AppThemeTokens>()!.radii;
    return Semantics(
      label: label,
      button: onTap != null,
      // O `excludeSemantics` tira a ação do InkWell da árvore; ela é repetida
      // aqui para o leitor de tela poder tocar.
      onTap: onTap,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
            // O ripple fica por cima: por baixo, a imagem o esconderia.
            if (onTap != null)
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(radii.md),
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
