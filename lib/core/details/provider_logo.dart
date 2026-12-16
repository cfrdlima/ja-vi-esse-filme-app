import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../network/tmdb_image_url.dart';
import '../theme/app_motion.dart';
import '../theme/app_sizes.dart';
import '../theme/app_theme_tokens.dart';

/// O logo quadrado de um serviço de streaming, ou um ícone sem ele.
class ProviderLogo extends StatelessWidget {
  const ProviderLogo({required this.path, super.key});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final radii = Theme.of(context).extension<AppThemeTokens>()!.radii;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radii.sm),
      child: SizedBox.square(
        dimension: AppSizes.providerLogo,
        child: _LogoImage(path: path),
      ),
    );
  }
}

class _LogoImage extends StatelessWidget {
  const _LogoImage({required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    if (path == null) return const _LogoPlaceholder();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return CachedNetworkImage(
      imageUrl: TmdbImageUrl.providerLogo(path).toString(),
      fit: BoxFit.cover,
      fadeInDuration: reduceMotion ? Duration.zero : AppMotion.medium,
      fadeOutDuration: reduceMotion ? Duration.zero : AppMotion.short,
      placeholder: (_, _) => const _LogoPlaceholder(),
      errorWidget: (_, _, _) => const _LogoPlaceholder(),
    );
  }
}

class _LogoPlaceholder extends StatelessWidget {
  const _LogoPlaceholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(child: Icon(Icons.live_tv, color: colors.onSurfaceVariant)),
    );
  }
}
