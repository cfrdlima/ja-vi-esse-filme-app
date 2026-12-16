import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/details/card_button.dart';
import '../../../../core/details/card_row.dart';
import '../../../../core/details/details_state.dart';
import '../../../../core/details/text_scaled_width.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/retry_wait.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/poster_skeleton.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../core/widgets/skeleton_pulse.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../state/saga_notifier.dart';
import 'movie_poster.dart';

/// "A saga completa" nos Detalhes do filme (override `detalhes.md`). Carrega à
/// parte, para uma falha nela não derrubar os Detalhes, e some quando não há
/// outro filme para mostrar.
class SagaSection extends StatelessWidget {
  const SagaSection({
    required this.collectionId,
    required this.movieId,
    required this.onMovieTap,
    super.key,
  });

  final int collectionId;

  /// O filme aberto, marcado na fileira.
  final int movieId;
  final ValueChanged<Movie> onMovieTap;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) {
      final notifier = SagaNotifier(
        repository: context.read<MovieRepository>(),
        collectionId: collectionId,
      );
      unawaited(notifier.load());
      return notifier;
    },
    child: Consumer<SagaNotifier>(
      builder: (_, notifier, _) => switch (notifier.state) {
        DetailsLoading() => const _Titled(child: _Loading()),
        DetailsNotFound() => const SizedBox.shrink(),
        DetailsError(:final failure) => _Titled(
          child: _Error(failure: failure, onRetry: notifier.load),
        ),
        DetailsLoaded(:final details) when details.movies.length < 2 =>
          const SizedBox.shrink(),
        DetailsLoaded(:final details) => _Titled(
          child: _SagaRow(
            movies: details.movies,
            openMovieId: movieId,
            onMovieTap: onMovieTap,
          ),
        ),
      },
    ),
  );
}

/// Começa no filme anterior ao aberto: numa saga longa, o aberto não fica
/// escondido no fim da fileira.
class _SagaRow extends StatelessWidget {
  const _SagaRow({
    required this.movies,
    required this.openMovieId,
    required this.onMovieTap,
  });

  final List<Movie> movies;
  final int openMovieId;
  final ValueChanged<Movie> onMovieTap;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final cardExtent =
        textScaledWidth(context, AppSizes.recommendedPosterWidth) + spacing.sm;
    final openIndex = movies.indexWhere((movie) => movie.id == openMovieId);
    return CardRow(
      initialOffset: openIndex > 1 ? (openIndex - 1) * cardExtent : 0,
      cards: [
        for (final movie in movies)
          _SagaCard(
            key: ValueKey(movie.id),
            movie: movie,
            onTap: movie.id == openMovieId ? null : () => onMovieTap(movie),
          ),
      ],
    );
  }
}

/// O respiro de cima vem junto: sem a seção, ele não pode sobrar.
class _Titled extends StatelessWidget {
  const _Titled({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Padding(
      padding: EdgeInsets.only(top: spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(text: AppLocalizations.of(context).detailsSagaTitle),
          SizedBox(height: spacing.sm),
          child,
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  static const _cardCount = 3;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).sagaLoading,
    child: ExcludeSemantics(
      child: SkeletonPulse(
        builder: (context, opacity) => CardRow(
          cards: [
            for (var i = 0; i < _cardCount; i++)
              SizedBox(
                width: textScaledWidth(
                  context,
                  AppSizes.recommendedPosterWidth,
                ),
                child: PosterSkeleton(opacity: opacity),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Error extends StatelessWidget {
  const _Error({required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          failureMessage(AppLocalizations.of(context), failure),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        RetryButton.text(onPressed: onRetry, wait: retryWaitOf(failure)),
      ],
    );
  }
}

class _SagaCard extends StatelessWidget {
  const _SagaCard({required this.movie, required this.onTap, super.key});

  final Movie movie;

  /// `null` no filme que já está aberto.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final title = movie.title.isEmpty ? l10n.movieUntitled : movie.title;
    final note = onTap == null
        ? l10n.sagaCurrentMovie
        : switch (movie.releaseDate) {
            final date? => '${date.year}',
            null => l10n.sagaNoDate,
          };
    return CardButton(
      label: l10n.sagaMovieSemantics(title, note),
      width: textScaledWidth(context, AppSizes.recommendedPosterWidth),
      onTap: onTap,
      children: [
        MoviePoster(movie: movie),
        SizedBox(height: spacing.xs),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
        Text(
          note,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
