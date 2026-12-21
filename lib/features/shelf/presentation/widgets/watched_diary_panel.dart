import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/failure_message.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/watched_on.dart';
import '../state/watched_diary_notifier.dart';
import '../state/watched_diary_state.dart';
import 'comment_dialog.dart';

/// A nota, o comentário e o dia em que assistiu, abaixo das marcas (override
/// `detalhes.md`, "Nota e dia em que assistiu" e "Comentário"). Lê o
/// [WatchedDiaryNotifier] do contexto.
class WatchedDiaryPanel extends StatelessWidget {
  const WatchedDiaryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<WatchedDiaryNotifier>();
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return switch (notifier.state) {
      DiaryHidden() => const SizedBox.shrink(),
      final DiaryReady ready => Padding(
        padding: EdgeInsets.only(top: spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RatingRow(state: ready, notifier: notifier),
            _CommentRow(state: ready, notifier: notifier),
            SizedBox(height: spacing.sm),
            _DayRow(state: ready, notifier: notifier),
            if (ready.failure case final failure?)
              _DiaryFailure(
                message: failureMessage(AppLocalizations.of(context), failure),
                onRetry: notifier.retryWrite,
              ),
          ],
        ),
      ),
    };
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.state, required this.notifier});

  final DiaryReady state;
  final WatchedDiaryNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rating = state.rating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // O nó das estrelas já leva o rótulo: lido aqui, sairia duas vezes.
        ExcludeSemantics(
          child: Text(l10n.diaryRatingLabel, style: theme.textTheme.titleSmall),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Um nó só, ajustável de meia em meia estrela: as estrelas
            // ficam fora da árvore de semântica.
            Semantics(
              key: const ValueKey('diary-stars'),
              label: l10n.diaryRatingLabel,
              value: _valueOf(l10n, rating),
              slider: true,
              increasedValue: _valueOf(l10n, state.increasedRating),
              decreasedValue: _valueOf(l10n, state.decreasedRating),
              // Sem ação no limite: o leitor de tela não oferece o que não
              // muda nada.
              onIncrease: rating?.halfStars == Rating.maxHalfStars
                  ? null
                  : notifier.increase,
              onDecrease: rating == null ? null : notifier.decrease,
              container: true,
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var star = 1; star <= 5; star++)
                      _Star(
                        key: ValueKey('diary-star-$star'),
                        icon: _iconFor(star, rating),
                        onPressed: () => notifier.tapStar(star),
                      ),
                  ],
                ),
              ),
            ),
            if (rating != null) ...[
              // O nó das estrelas já leva o valor.
              ExcludeSemantics(
                child: Text(
                  _valueOf(l10n, rating),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              TextButton(
                onPressed: notifier.clearRating,
                child: Text(l10n.diaryClearRating),
              ),
            ],
          ],
        ),
      ],
    );
  }

  static String _valueOf(AppLocalizations l10n, Rating? rating) =>
      rating == null ? l10n.diaryNoRating : l10n.diaryRatingValue(rating.stars);

  static IconData _iconFor(int star, Rating? rating) {
    final halfStars = rating?.halfStars ?? 0;
    if (halfStars >= star * 2) return Icons.star;
    if (halfStars == star * 2 - 1) return Icons.star_half;
    return Icons.star_border;
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.icon, required this.onPressed, super.key});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      icon: Icon(icon),
      color: icon == Icons.star_border
          ? colors.onSurfaceVariant
          : colors.primary,
      constraints: const BoxConstraints(
        minWidth: AppSizes.minTouchTarget,
        minHeight: AppSizes.minTouchTarget,
      ),
      onPressed: onPressed,
    );
  }
}

class _CommentRow extends StatefulWidget {
  const _CommentRow({required this.state, required this.notifier});

  final DiaryReady state;
  final WatchedDiaryNotifier notifier;

  @override
  State<_CommentRow> createState() => _CommentRowState();
}

class _CommentRowState extends State<_CommentRow> {
  // Um só para o botão e o cartão: gravar ou apagar troca um pelo outro, e o
  // foco se perderia com o que sai.
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final comment = widget.state.comment;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.sm),
      child: comment == null
          ? OutlinedButton.icon(
              focusNode: _focus,
              icon: const Icon(Icons.edit_outlined),
              label: Text(AppLocalizations.of(context).commentWrite),
              onPressed: () => unawaited(_edit(context)),
            )
          : _CommentCard(
              comment: comment,
              focusNode: _focus,
              onTap: () => unawaited(_edit(context)),
            ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final answer = await CommentDialog.show(
      context,
      initial: widget.state.refusedComment ?? widget.state.comment,
    );
    // Os Detalhes podem ter saído com o diálogo aberto.
    if (answer == null || !context.mounted) return;
    widget.notifier.writeComment(answer.comment);
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.comment,
    required this.focusNode,
    required this.onTap,
  });

  final Comment comment;
  final FocusNode focusNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    // Um nó só: a dica diz ao leitor de tela que o toque edita.
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Tooltip(
          message: l10n.commentEdit,
          child: Card(
            margin: EdgeInsets.zero,
            color: colors.surfaceContainerHigh,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              focusNode: focusNode,
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.all(spacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.commentLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                          SizedBox(height: spacing.xs),
                          Text(comment.value, style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                    SizedBox(width: spacing.sm),
                    Icon(Icons.edit_outlined, color: colors.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.state, required this.notifier});

  final DiaryReady state;
  final WatchedDiaryNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final chosen = state.watchedOn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.diaryDayLabel, style: theme.textTheme.titleSmall),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.event),
              // Dentro do rótulo, a dica entra no nó do botão; sem ela, o
              // leitor de tela leria só a data.
              label: Tooltip(
                message: l10n.diaryChooseDay,
                child: Text(
                  chosen == null
                      ? l10n.diarySuggestedDay(_dateOf(state.markedOn))
                      : l10n.diaryChosenDay(_dateOf(chosen)),
                  style: chosen == null
                      ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
                      : null,
                ),
              ),
              onPressed: () => unawaited(_pickDay(context)),
            ),
            if (chosen != null)
              TextButton(
                onPressed: notifier.clearWatchedOn,
                child: Text(l10n.diaryClearDay),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickDay(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOf(state.watchedOn ?? state.markedOn),
      firstDate: DateTime(WatchedOn.firstYear),
      lastDate: _dateOf(notifier.today()),
    );
    // Os Detalhes podem ter saído com o seletor aberto.
    if (picked == null || !context.mounted) return;
    notifier.chooseWatchedOn(WatchedOn.fromLocal(picked));
  }

  static DateTime _dateOf(WatchedOn day) =>
      DateTime(day.year, day.month, day.day);
}

class _DiaryFailure extends StatelessWidget {
  const _DiaryFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    return Semantics(
      liveRegion: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: spacing.sm,
        children: [
          Text(message, style: theme.textTheme.bodyMedium),
          RetryButton.text(onPressed: onRetry),
        ],
      ),
    );
  }
}
