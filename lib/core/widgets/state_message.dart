import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';

/// Mensagem centralizada do vazio e do erro, com uma [action] opcional
/// abaixo.
class StateMessage extends StatelessWidget {
  const StateMessage({required this.message, this.action, super.key});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final action = this.action;
    // Rolável para a fonte grande não vazar em telas baixas.
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Região viva: na Buscar o foco fica no campo, e sem o anúncio
            // quem usa leitor de tela não sabe que a busca terminou vazia ou
            // falhou.
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (action != null) ...[SizedBox(height: spacing.md), action],
          ],
        ),
      ),
    );
  }
}
