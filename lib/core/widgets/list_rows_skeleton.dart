import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';
import 'skeleton_pulse.dart';

/// Skeleton de linhas, para a aba Listas, a folha Adicionar à lista
/// (override `estante.md`) e os episódios de uma temporada: o mesmo
/// pulso dos pôsteres.
class ListRowsSkeleton extends StatelessWidget {
  const ListRowsSkeleton({required this.label, this.rows = 6, super.key});

  final String label;
  final int rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppThemeTokens>()!;
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SkeletonPulse(
          builder: (_, opacity) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rows; i++)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spacing.md,
                    vertical: tokens.spacing.xs,
                  ),
                  child: FadeTransition(
                    opacity: opacity,
                    child: Container(
                      height: kMinInteractiveDimension,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(tokens.radii.md),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
