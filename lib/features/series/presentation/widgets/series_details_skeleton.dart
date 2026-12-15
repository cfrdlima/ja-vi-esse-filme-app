import 'package:flutter/material.dart';

import '../../../../core/details/details_skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/series.dart';
import 'series_poster.dart';
import 'series_poster_hero.dart';

/// Carregando dos detalhes da série. Com o [preview] vindo da grade, o pôster
/// de verdade já aparece no lugar.
class SeriesDetailsSkeleton extends StatelessWidget {
  const SeriesDetailsSkeleton({this.preview, this.posterKey, super.key});

  final Series? preview;

  /// Ver `DetailsScaffold`: é a mesma chave do conteúdo.
  final Key? posterKey;

  @override
  Widget build(BuildContext context) => DetailsSkeleton(
    label: AppLocalizations.of(context).seriesDetailsLoading,
    poster: switch (preview) {
      final preview? => SeriesPosterHero(
        key: posterKey,
        seriesId: preview.id,
        child: SeriesPoster(series: preview),
      ),
      null => null,
    },
  );
}
