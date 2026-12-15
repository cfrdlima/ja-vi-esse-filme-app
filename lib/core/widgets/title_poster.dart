import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../network/tmdb_image_url.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme_tokens.dart';

/// Pôster 2:3 de um filme ou de uma série. Sem [posterPath], enquanto carrega
/// ou se a imagem falhar, mostra um placeholder desenhado. Com [onTap], vira
/// um botão do tamanho do pôster.
class TitlePoster extends StatelessWidget {
  const TitlePoster({
    required this.posterPath,
    required this.label,
    required this.placeholderIcon,
    this.onTap,
    super.key,
  });

  final String? posterPath;

  /// O que o leitor de tela lê; nunca vazio.
  final String label;
  final IconData placeholderIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radii = Theme.of(context).extension<AppThemeTokens>()!.radii;
    final path = posterPath;
    final onTap = this.onTap;
    return Semantics(
      label: label,
      image: true,
      // O `excludeSemantics` tira a ação do InkWell da árvore; ela é repetida
      // aqui para o leitor de tela poder tocar.
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radii.md),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (path == null)
                _PosterPlaceholder(icon: placeholderIcon)
              else
                _PosterImage(path: path, icon: placeholderIcon),
              // O ripple fica por cima: por baixo, a imagem o esconderia.
              if (onTap != null)
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onTap),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterImage extends StatelessWidget {
  const _PosterImage({required this.path, required this.icon});

  final String path;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // Decodifica no tamanho do arquivo (w342), sem `memCacheWidth`: a grade,
    // os detalhes e o Hero em voo dividem a mesma imagem no cache, e o pôster
    // voa já desenhado, sem passar pelo placeholder.
    return CachedNetworkImage(
      imageUrl: TmdbImageUrl.poster(path).toString(),
      fit: BoxFit.cover,
      fadeInDuration: reduceMotion ? Duration.zero : AppMotion.medium,
      fadeOutDuration: reduceMotion ? Duration.zero : AppMotion.short,
      placeholder: (_, _) => _PosterPlaceholder(icon: icon),
      errorWidget: (_, _, _) => _PosterPlaceholder(icon: icon),
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(child: Icon(icon, color: colors.onSurfaceVariant)),
    );
  }
}
