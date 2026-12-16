import 'package:flutter/material.dart';

import '../../../../core/details/card_button.dart';
import '../../../../core/details/card_row.dart';
import '../../../../core/details/text_scaled_width.dart';
import '../../../../core/details/titled_section.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/season.dart';
import '../formatting/season_label.dart';
import 'series_poster.dart';

/// "Temporadas" nos Detalhes da série (override `detalhes.md`).
class SeasonsSection extends StatelessWidget {
  const SeasonsSection({
    required this.seasons,
    required this.onSeasonTap,
    super.key,
  });

  final List<SeasonSummary> seasons;
  final ValueChanged<SeasonSummary> onSeasonTap;

  @override
  Widget build(BuildContext context) => TitledSection(
    title: AppLocalizations.of(context).detailsSeasonsTitle,
    child: CardRow(
      cards: [
        for (final season in seasons)
          _SeasonCard(
            key: ValueKey(season.number),
            season: season,
            onTap: () => onSeasonTap(season),
          ),
      ],
    ),
  );
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({required this.season, required this.onTap, super.key});

  final SeasonSummary season;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final name = seasonLabel(l10n, number: season.number, name: season.name);
    final episodes = l10n.episodeCount(season.episodeCount);
    return CardButton(
      label: l10n.seasonSemantics(name, episodes),
      width: textScaledWidth(context, AppSizes.recommendedPosterWidth),
      onTap: onTap,
      children: [
        SeriesPoster.labeled(posterPath: season.posterPath, label: name),
        SizedBox(height: spacing.xs),
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
        Text(
          episodes,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
