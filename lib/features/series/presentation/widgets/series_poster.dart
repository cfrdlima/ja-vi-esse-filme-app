import 'package:flutter/material.dart';

import '../../../../core/widgets/title_poster.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/series.dart';

/// Pôster de uma série na grade, lido pelo nome dela.
class SeriesPoster extends StatelessWidget {
  const SeriesPoster({required this.series, super.key});

  final Series series;

  @override
  Widget build(BuildContext context) => TitlePoster(
    posterPath: series.posterPath,
    label: series.name.isEmpty
        ? AppLocalizations.of(context).seriesUntitled
        : series.name,
    placeholderIcon: Icons.tv_outlined,
  );
}
