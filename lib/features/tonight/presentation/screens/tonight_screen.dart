import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/retry_wait.dart';
import '../../../../core/explore/title_filter.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/filter_chip_menu.dart';
import '../../../../core/widgets/media_kind_selector.dart';
import '../../../../core/widgets/poster_skeleton.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/skeleton_pulse.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../core/widgets/title_filters_bar.dart';
import '../../../../core/widgets/title_poster.dart';
import '../../../../core/widgets/tmdb_rating.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../streamings/presentation/widgets/my_streamings_filter.dart';
import '../../domain/entities/suggestion.dart';
import '../state/tonight_notifier.dart';
import '../state/tonight_state.dart';

/// "O que ver hoje?": um título sorteado e as escolhas do sorteio (override
/// `sortear.md`).
class TonightScreen<G extends Object> extends StatefulWidget {
  const TonightScreen({
    required this.genres,
    required this.animation,
    required this.genreLabelOf,
    required this.kind,
    required this.selectorKey,
    required this.onKindSelected,
    required this.untitledLabel,
    required this.placeholderIcon,
    required this.onOpen,
    required this.onChooseStreamings,
    super.key,
  });

  final List<G> genres;

  /// O gênero dos desenhos, que não vale junto com o "Sem desenhos": cada um
  /// some enquanto o outro está escolhido.
  final G animation;
  final String Function(G genre) genreLabelOf;

  /// Cada tipo tem os filtros que o TMDB aceita nele.
  final MediaKind kind;

  /// Filmes e séries são telas distintas: com a chave, o seletor passa de uma
  /// para a outra sem perder o foco do leitor de tela nem a animação.
  final GlobalKey selectorKey;

  /// A troca para o outro tipo, com o que segue a pessoa nela
  /// ([TitleFilter.sharedByKinds]).
  final void Function(MediaKind kind, TitleFilter shared) onKindSelected;

  /// O nome de um título que o TMDB manda sem nome.
  final String untitledLabel;
  final IconData placeholderIcon;
  final ValueChanged<Suggestion> onOpen;

  /// Abre a escolha dos serviços de streaming.
  final Future<void> Function() onChooseStreamings;

  @override
  State<TonightScreen<G>> createState() => _TonightScreenState<G>();
}

class _TonightScreenState<G extends Object> extends State<TonightScreen<G>> {
  final _resultKey = GlobalKey();

  /// Com os filtros abertos ou a fonte grande, o resultado fica abaixo da
  /// dobra, e o toque pareceria não ter feito nada. Quem troca um filtro
  /// continua onde está, para escolher outro.
  Future<void> _drawAgain(TonightNotifier<G> notifier) async {
    await notifier.draw();
    if (!mounted || notifier.state is TonightLoading) return;
    // O resultado só tem o tamanho certo depois de desenhado.
    await WidgetsBinding.instance.endOfFrame;
    final result = _resultKey.currentContext;
    if (result == null || !result.mounted) return;
    await Scrollable.ensureVisible(
      result,
      duration: MediaQuery.disableAnimationsOf(result)
          ? Duration.zero
          : kThemeAnimationDuration,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TonightScreen(
      :genres,
      :animation,
      :genreLabelOf,
      :kind,
      :selectorKey,
      :onKindSelected,
      :untitledLabel,
      :placeholderIcon,
      :onOpen,
      :onChooseStreamings,
    ) = widget;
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
          onAgain: () => unawaited(_drawAgain(notifier)),
        ),
        TonightEmpty() || TonightError() => null,
      },
      // Tudo montado, e não uma lista preguiçosa: rolar para longe da barra
      // fecharia o "Mais filtros".
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MediaKindSelector.compact(
              key: selectorKey,
              selected: kind,
              onSelected: (kind) =>
                  onKindSelected(kind, notifier.filter.sharedByKinds),
            ),
            MyStreamingsFilter(
              filter: notifier.filter,
              onChanged: notifier.applyFilter,
              onChoose: onChooseStreamings,
              builder: (chip) => TitleFiltersBar(
                kind: kind,
                filter: notifier.filter,
                onChanged: notifier.applyFilter,
                offersNoAnimation: notifier.genre != animation,
                leading: [
                  chip,
                  FilterChipMenu<G>(
                    title: l10n.filterGenre,
                    anyLabel: l10n.filterGenreAny,
                    options: notifier.filter.noAnimation
                        ? [...genres.where((genre) => genre != animation)]
                        : genres,
                    selected: notifier.genre,
                    labelOf: genreLabelOf,
                    onSelected: notifier.selectGenre,
                  ),
                ],
              ),
            ),
            Padding(
              key: _resultKey,
              padding: EdgeInsets.fromLTRB(
                spacing.md,
                spacing.sm,
                spacing.md,
                spacing.md,
              ),
              child: switch (notifier.state) {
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
            ),
          ],
        ),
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
