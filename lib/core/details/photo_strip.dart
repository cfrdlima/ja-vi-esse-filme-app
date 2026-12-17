import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_sizes.dart';
import '../theme/app_theme_tokens.dart';
import 'photo_image.dart';
import 'photo_viewer_screen.dart';

/// As fotos do título, numa faixa que rola para o lado. O toque abre a foto em
/// tela cheia (override `detalhes.md`).
class PhotoStrip extends StatelessWidget {
  const PhotoStrip({required this.photos, super.key});

  /// Os caminhos no TMDB.
  final List<String> photos;

  void _open(BuildContext context, int index) => unawaited(
    // Sobre a barra das abas: a foto usa a tela inteira.
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PhotoViewerScreen(photos: photos, initialIndex: index),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(tokens.radii.md);
    return SizedBox(
      height: AppSizes.photoWidth / AppSizes.photoAspectRatio,
      // Preguiçosa, ao contrário das outras fileiras: as fotos são pesadas. Ao
      // abrir os Detalhes só baixam as primeiras, e as outras conforme a faixa
      // anda.
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        separatorBuilder: (_, _) => SizedBox(width: tokens.spacing.sm),
        itemBuilder: (context, index) => Semantics(
          label: l10n.photoOf(index + 1, photos.length),
          image: true,
          button: true,
          // O `excludeSemantics` tira a ação do InkWell da árvore; ela é
          // repetida aqui para o leitor de tela poder tocar.
          onTap: () => _open(context, index),
          excludeSemantics: true,
          child: SizedBox(
            width: AppSizes.photoWidth,
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PhotoImage(path: photos[index], fit: BoxFit.cover),
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: radius,
                      onTap: () => _open(context, index),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
