import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_sizes.dart';
import '../theme/app_theme_tokens.dart';
import '../widgets/section_title.dart';
import 'age_rating.dart';
import 'cast_member.dart';
import 'cast_member_card.dart';
import 'recommended_card.dart';
import 'title_details.dart';
import 'trailer_list.dart';
import 'watch_section.dart';

/// Sucesso dos detalhes: cabeçalho, marcas, onde assistir, gêneros, sinopse,
/// elenco, trailers e recomendados (override `detalhes.md`). O que o TMDB não
/// mandou some, sem traço.
class DetailsContent extends StatelessWidget {
  const DetailsContent({
    required this.details,
    required this.title,
    required this.poster,
    required this.facts,
    required this.onCastTap,
    this.marks,
    this.recommended = const [],
    super.key,
  });

  final TitleDetails details;

  /// O título como aparece na tela, nunca vazio.
  final String title;
  final Widget poster;

  /// Linhas curtas abaixo do título, como a data e a duração.
  final List<String> facts;

  /// A pessoa tocada no elenco.
  final ValueChanged<CastMember> onCastTap;

  /// As marcas da Estante, logo abaixo do cabeçalho.
  final Widget? marks;

  /// Os títulos de "Recomendados"; vazia, a seção some.
  final List<RecommendedCard> recommended;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.md),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readableWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(
                title: title,
                poster: poster,
                facts: facts,
                ageRating: details.ageRating,
                voteAverage: details.voteAverage,
              ),
              if (marks case final marks?) ...[
                SizedBox(height: spacing.md),
                marks,
              ],
              if (!details.watchOptions.isEmpty) ...[
                SizedBox(height: spacing.lg),
                WatchSection(options: details.watchOptions),
              ],
              if (details.genres.isNotEmpty) ...[
                SizedBox(height: spacing.md),
                _Genres(genres: details.genres),
              ],
              SizedBox(height: spacing.lg),
              SectionTitle(text: l10n.detailsOverviewTitle),
              SizedBox(height: spacing.sm),
              _Overview(text: details.overview),
              if (details.cast.isNotEmpty) ...[
                SizedBox(height: spacing.lg),
                SectionTitle(text: l10n.detailsCastTitle),
                SizedBox(height: spacing.sm),
                _CardRow(
                  cards: [
                    for (final member in details.cast)
                      CastMemberCard(
                        member: member,
                        onTap: () => onCastTap(member),
                      ),
                  ],
                ),
              ],
              if (details.trailers.isNotEmpty) ...[
                SizedBox(height: spacing.lg),
                SectionTitle(text: l10n.detailsTrailersTitle),
                SizedBox(height: spacing.sm),
                TrailerList(trailers: details.trailers),
              ],
              if (recommended.isNotEmpty) ...[
                SizedBox(height: spacing.lg),
                SectionTitle(text: l10n.detailsRecommendedTitle),
                SizedBox(height: spacing.sm),
                _CardRow(cards: recommended),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.poster,
    required this.facts,
    required this.ageRating,
    required this.voteAverage,
  });

  final String title;
  final Widget poster;
  final List<String> facts;
  final AgeRating? ageRating;
  final double voteAverage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: AppSizes.detailsPosterWidth, child: poster),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.xs,
            children: [
              Text(title, style: theme.textTheme.headlineSmall),
              for (final fact in facts) _Meta(text: fact),
              if (ageRating case final rating?) _AgeRating(rating: rating),
              if (voteAverage > 0) _Rating(voteAverage: voteAverage),
            ],
          ),
        ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// A frase inteira, e não o selo oficial ("12"), para ser entendida por quem
/// não conhece o código (override `detalhes.md`).
class _AgeRating extends StatelessWidget {
  const _AgeRating({required this.rating});

  final AgeRating rating;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.ageRatingSemantics(rating.minimumAge),
      excludeSemantics: true,
      child: _Meta(text: l10n.ageRating(rating.minimumAge)),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.voteAverage});

  final double voteAverage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.ratingSemantics(voteAverage),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: theme.colorScheme.primary),
          SizedBox(width: spacing.xs),
          Text(l10n.rating(voteAverage), style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

/// Rótulos não interativos que quebram linha com fonte grande.
class _Genres extends StatelessWidget {
  const _Genres({required this.genres});

  final List<String> genres;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.sm,
      children: [for (final genre in genres) Chip(label: Text(genre))],
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (text.isNotEmpty) return Text(text, style: theme.textTheme.bodyLarge);
    return Text(
      AppLocalizations.of(context).detailsNoOverview,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Fileira horizontal sem altura fixa, para o elenco e os recomendados: são no
/// máximo 15 cartões, e a altura acompanha a fonte grande (override
/// `detalhes.md`).
class _CardRow extends StatelessWidget {
  const _CardRow({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.sm,
        children: cards,
      ),
    );
  }
}
