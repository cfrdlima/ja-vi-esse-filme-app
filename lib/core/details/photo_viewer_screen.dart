import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme_tokens.dart';
import 'photo_image.dart';

/// As fotos em tela cheia, uma por vez. Passa arrastando ou pelos botões.
class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({
    required this.photos,
    required this.initialIndex,
    super.key,
  });

  final List<String> photos;
  final int initialIndex;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  void _goTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
      return;
    }
    unawaited(
      _controller.animateToPage(
        index,
        duration: AppMotion.medium,
        curve: AppMotion.curve,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final count = widget.photos.length;
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Semantics(
          liveRegion: true,
          child: Text(l10n.photoOf(_index + 1, count)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: count,
                onPageChanged: (index) => setState(() => _index = index),
                // O título já diz qual foto é.
                itemBuilder: (_, index) => ExcludeSemantics(
                  child: PhotoImage(
                    path: widget.photos[index],
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: spacing.lg,
                children: [
                  IconButton.filledTonal(
                    tooltip: l10n.photoPrevious,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _index == 0 ? null : () => _goTo(_index - 1),
                  ),
                  IconButton.filledTonal(
                    tooltip: l10n.photoNext,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _index == count - 1
                        ? null
                        : () => _goTo(_index + 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
