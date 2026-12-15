import 'package:flutter/material.dart';

import '../theme/app_sizes.dart';
import '../theme/app_theme_tokens.dart';
import '../widgets/poster_skeleton.dart';
import '../widgets/skeleton_pulse.dart';

/// Carregando dos detalhes: o pôster, as linhas do cabeçalho e um bloco de
/// parágrafo, no lugar em que o conteúdo vai aparecer.
class DetailsSkeleton extends StatelessWidget {
  const DetailsSkeleton({required this.label, this.poster, super.key});

  /// O que o leitor de tela anuncia.
  final String label;

  /// O pôster vindo da grade, que fica no lugar do bloco para o `Hero` ter
  /// onde pousar antes de os detalhes chegarem.
  final Widget? poster;

  static const _headerLines = [1.0, 0.6, 0.4];
  static const _paragraphLines = [1.0, 1.0, 1.0, 0.7];

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SkeletonPulse(
          builder: (_, opacity) => SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.md),
            // A mesma largura máxima do conteúdo, para nada pular de lugar
            // no tablet quando o conteúdo chega.
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.readableWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: AppSizes.detailsPosterWidth,
                          child: poster ?? PosterSkeleton(opacity: opacity),
                        ),
                        SizedBox(width: spacing.md),
                        Expanded(
                          child: _Lines(widths: _headerLines, opacity: opacity),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.lg),
                    _Lines(widths: _paragraphLines, opacity: opacity),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barras com a altura de uma linha de texto, cada uma com uma fração da
/// largura disponível.
class _Lines extends StatelessWidget {
  const _Lines({required this.widths, required this.opacity});

  final List<double> widths;
  final Animation<double> opacity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppThemeTokens>()!;
    // O tamanho da letra do corpo, com a escala do sistema: com a fonte
    // grande, o texto que chega no lugar cresce, e a linha cresce junto.
    final lineHeight = MediaQuery.textScalerOf(
      context,
    ).scale(theme.textTheme.bodyLarge!.fontSize!);
    return FadeTransition(
      opacity: opacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final width in widths)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.spacing.sm),
              child: FractionallySizedBox(
                widthFactor: width,
                child: Container(
                  height: lineHeight,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(tokens.radii.sm),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
