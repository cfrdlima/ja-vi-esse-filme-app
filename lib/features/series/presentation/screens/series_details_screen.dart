import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/details/cast_member.dart';
import '../../../../core/details/details_scaffold.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/season.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_details.dart';
import '../state/series_details_notifier.dart';
import '../widgets/series_details_content.dart';
import '../widgets/series_details_skeleton.dart';

/// Detalhes de uma série, numa rota dentro da aba que a abriu.
class SeriesDetailsScreen extends StatelessWidget {
  const SeriesDetailsScreen({
    required this.onRecommendedTap,
    required this.onCastTap,
    required this.onSeasonTap,
    this.preview,
    super.key,
  });

  /// A série tocada em "Recomendados".
  final ValueChanged<Series> onRecommendedTap;

  /// A pessoa tocada no elenco.
  final ValueChanged<CastMember> onCastTap;
  final ValueChanged<SeasonSummary> onSeasonTap;

  /// A série tocada na grade, para o pôster aparecer antes dos detalhes.
  final Series? preview;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<SeriesDetailsNotifier>();
    final l10n = AppLocalizations.of(context);
    return DetailsScaffold<SeriesDetails>(
      state: notifier.state,
      titleOf: (details) => details.title,
      untitledLabel: l10n.seriesUntitled,
      notFoundMessage: l10n.seriesNotFound,
      onRetry: notifier.load,
      skeletonBuilder: (posterKey) =>
          SeriesDetailsSkeleton(preview: preview, posterKey: posterKey),
      contentBuilder: (details, posterKey) => SeriesDetailsContent(
        details: details,
        posterKey: posterKey,
        onRecommendedTap: onRecommendedTap,
        onCastTap: onCastTap,
        onSeasonTap: onSeasonTap,
      ),
    );
  }
}
