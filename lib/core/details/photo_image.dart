import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../network/tmdb_image_url.dart';

/// Uma foto do TMDB. Enquanto carrega ou se falhar, um quadro com o ícone,
/// nunca uma imagem quebrada. Quem a usa dá o rótulo do leitor de tela.
class PhotoImage extends StatelessWidget {
  const PhotoImage({required this.path, required this.fit, super.key});

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    imageUrl: TmdbImageUrl.backdrop(path).toString(),
    fit: fit,
    placeholder: (_, _) => const _Placeholder(),
    errorWidget: (_, _, _) => const _Placeholder(),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: Icon(Icons.image_outlined, color: colors.onSurfaceVariant),
      ),
    );
  }
}
