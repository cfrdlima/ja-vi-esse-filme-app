import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/retry_wait.dart';
import '../../../../core/explore/title_filter.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/filter_chip_menu.dart';
import '../../../../core/widgets/poster_skeleton.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/skeleton_pulse.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../core/widgets/title_poster.dart';
import '../../../../core/widgets/tmdb_rating.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../streamings/presentation/widgets/my_streamings_chip.dart';
import '../../domain/entities/suggestion.dart';
import '../state/tonight_notifier.dart';
import '../state/tonight_state.dart';

/// "O que ver hoje?": um título sorteado e as escolhas do sorteio (override
/// `sortear.md`).
class TonightScreen<G extends Object> extends StatelessWidget {
  const TonightScreen({
    required this.genres,
    required this.genreLabelOf,
    required this.withRuntime,
    required this.untitledLabel,
    required this.placeholderIcon,
    required this.onOpen,
    required this.onChooseStreamings,
    super.key,
  });

  final List<G> genres;
  final String Function(G genre) genreLabelOf;

  /// Só os filmes: nas séries, a duração do TMDB é a de um episódio.
  final bool withRuntime;

  /// O nome de um título que o TMDB manda sem nome.
  final String untitledLabel;
  final IconData placeholderIcon;
  final ValueChanged<Suggestion> onOpen;

  /// Abre a escolha dos serviços de streaming.
  final Future<void> Function() onChooseStreamings;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<TonightNotifier<G>>();
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tonightTitle)),
      // Fora da rolagem: "Sortear outro" fica no mesmo lugar a cada sorteio.
      bottomNavigationBar: switch (notifier.state) {
        TonightLoading() || TonightDrawn() => _Actions(
          onOpen: switch (notifier.state) {
            TonightDrawn(:final suggestion) => () => onOpen(suggestion),
            _ => null,
          },
          onAgain: () => unawaited(notifier.draw()),
        ),
        TonightEmpty() || TonightError() => null,
      },
      body: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: [
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              MyStreamingsChip(
                filter: notifier.filter,
                onChanged: notifier.applyFilter,
                onChoose: onChooseStreamings,
              ),
              FilterChipMenu<G>(
                title: l10n.filterGenre,
                anyLabel: l10n.filterGenreAny,
                options: genres,
                selected: notifier.genre,
                labelOf: genreLabelOf,
                onSelected: notifier.selectGenre,
              ),
              if (withRuntime)
                FilterChipMenu<MovieRuntime>(
                  title: l10n.filterRuntime,
                  anyLabel: l10n.filterRuntimeAny,
                  options: MovieRuntime.values,
                  selected: notifier.filter.runtime,
                  labelOf: (runtime) => switch (runtime) {
                    MovieRuntime.upTo90 => l10n.filterRuntimeUpTo90,
                    MovieRuntime.upTo120 => l10n.filterRuntimeUpTo120,
                    MovieRuntime.over120 => l10n.filterRuntimeOver120,
                  },
                  onSelected: (runtime) => notifier.applyFilter(
                    notifier.filter.withRuntime(runtime),
                  ),
                ),
            ],
          ),
          SizedBox(height: spacing.md),
          switch (notifier.state) {
            TonightLoading() => const _DrawSkeleton(),
            TonightDrawn(:final suggestion) => _Drawn(
              suggestion: suggestion,
              untitledLabel: untitledLabel,
              placeholderIcon: placeholderIcon,
              onOpen: () => onOpen(suggestion),
            ),
            TonightEmpty() => StateMessage(
              message: l10n.tonightEmpty,
              // Sem escolha nenhuma para limpar, resta sortear de novo.
              action: notifier.hasChoices
                  ? FilledButton(
                      onPressed: notifier.clearFilters,
                      child: Text(l10n.filterClear),
                    )
                  : RetryButton.filled(onPressed: notifier.draw),
            ),
            TonightError(:final failure) => StateMessage(
              message: failureMessage(l10n, failure),
              action: RetryButton.filled(
                onPressed: notifier.draw,
                wait: retryWaitOf(failure),
              ),
            ),
          },
        ],
      ),
    );
  }
}

class _DrawSkeleton extends StatelessWidget {
  const _DrawSkeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).tonightLoading,
    liveRegion: true,
    child: Center(
      child: SizedBox(
        width: AppSizes.drawnPosterWidth,
        child: SkeletonPulse(
          builder: (_, opacity) => PosterSkeleton(opacity: opacity),
        ),
      ),
    ),
  );
}

class _Drawn extends StatelessWidget {
  const _Drawn({
    required this.suggestion,
    required this.untitledLabel,
    required this.placeholderIcon,
    required this.onOpen,
  });

  final Suggestion suggestion;
  final String untitledLabel;
  final IconData placeholderIcon;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final title = suggestion.title.isEmpty ? untitledLabel : suggestion.title;
    return Column(
      children: [
        SizedBox(
          width: AppSizes.drawnPosterWidth,
          // O leitor de tela já lê o título e o "Ver detalhes" logo abaixo.
          child: ExcludeSemantics(
            child: TitlePoster(
              posterPath: suggestion.posterPath,
              label: title,
              placeholderIcon: placeholderIcon,
              onTap: onOpen,
            ),
          ),
        ),
        SizedBox(height: spacing.md),
        Semantics(
          liveRegion: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
        ),
        SizedBox(height: spacing.xs),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: spacing.md,
          children: [
            if (suggestion.date case final date?)
              Text(
                '${date.year}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            TmdbRating(voteAverage: suggestion.voteAverage),
          ],
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.onOpen, required this.onAgain});

  /// Nulo enquanto não há título sorteado.
  final VoidCallback? onOpen;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.all(spacing.md),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: spacing.sm,
        runSpacing: spacing.sm,
        children: [
          FilledButton(onPressed: onOpen, child: Text(l10n.tonightOpen)),
          OutlinedButton.icon(
            onPressed: onAgain,
            icon: const Icon(Icons.casino_outlined),
            label: Text(l10n.tonightAgain),
          ),
        ],
      ),
    );
  }
}
