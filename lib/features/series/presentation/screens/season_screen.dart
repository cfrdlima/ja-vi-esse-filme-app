import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/details/details_scaffold.dart';
import '../../../../core/l10n/runtime_format.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/expandable_text.dart';
import '../../../../core/widgets/list_rows_skeleton.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/season.dart';
import '../formatting/season_label.dart';
import '../state/season_notifier.dart';

/// Os episódios de uma temporada, só para leitura (override `temporada.md`).
class SeasonScreen extends StatelessWidget {
  const SeasonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<SeasonNotifier>();
    final l10n = AppLocalizations.of(context);
    return DetailsScaffold<Season>(
      state: notifier.state,
      titleOf: (season) =>
          seasonLabel(l10n, number: season.number, name: season.name),
      untitledLabel: '',
      notFoundMessage: l10n.seasonNotFound,
      onRetry: notifier.load,
      skeletonBuilder: (_) => SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: ListRowsSkeleton(label: l10n.seasonLoading),
      ),
      contentBuilder: (season, _) => season.episodes.isEmpty
          ? StateMessage(message: l10n.seasonNoEpisodes)
          : _Episodes(episodes: season.episodes),
    );
  }
}

class _Episodes extends StatelessWidget {
  const _Episodes({required this.episodes});

  final List<Episode> episodes;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return ListView.separated(
      padding: EdgeInsets.all(spacing.md),
      itemCount: episodes.length,
      separatorBuilder: (_, _) => SizedBox(height: spacing.lg),
      itemBuilder: (_, index) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readableWidth),
          child: _EpisodeTile(episode: episodes[index]),
        ),
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.episode});

  final Episode episode;

  // Sem nome próprio, o número não aparece duas vezes ("3. Episódio 3").
  static String _titleOf(AppLocalizations l10n, Episode episode) {
    final unnamed = l10n.episodeUnnamed(episode.number);
    return episode.name.isEmpty || episode.name == unnamed
        ? unnamed
        : l10n.episodeTitle(episode.number, episode.name);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final facts = [
      if (episode.airDate case final date?) l10n.releaseDate(date),
      if (episode.runtime case final runtime?) formatRuntime(l10n, runtime),
    ];
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.xs,
        children: [
          Semantics(
            header: true,
            child: Text(
              _titleOf(l10n, episode),
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (facts.isNotEmpty)
            Text(
              facts.join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (episode.overview.isNotEmpty)
            ExpandableText(text: episode.overview),
        ],
      ),
    );
  }
}
