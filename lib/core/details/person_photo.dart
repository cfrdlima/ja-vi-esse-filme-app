import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/app_theme_tokens.dart';

/// Foto 2:3 de uma pessoa do elenco, decodificada na [width] em que aparece.
/// Sem [url], enquanto carrega ou se a imagem falhar, mostra um placeholder
/// desenhado.
class PersonPhoto extends StatelessWidget {
  const PersonPhoto({required this.url, required this.width, super.key});

  final Uri? url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final radii = Theme.of(context).extension<AppThemeTokens>()!.radii;
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radii.md),
        child: switch (url) {
          final url? => _PhotoImage(url: url, width: width),
          null => const _PhotoPlaceholder(),
        },
      ),
    );
  }
}

class _PhotoImage extends StatelessWidget {
  const _PhotoImage({required this.url, required this.width});

  final Uri url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return CachedNetworkImage(
      imageUrl: url.toString(),
      fit: BoxFit.cover,
      memCacheWidth: (width * pixelRatio).round(),
      fadeInDuration: reduceMotion ? Duration.zero : AppMotion.medium,
      fadeOutDuration: reduceMotion ? Duration.zero : AppMotion.short,
      placeholder: (_, _) => const _PhotoPlaceholder(),
      errorWidget: (_, _, _) => const _PhotoPlaceholder(),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: Icon(Icons.person_outline, color: colors.onSurfaceVariant),
      ),
    );
  }
}
