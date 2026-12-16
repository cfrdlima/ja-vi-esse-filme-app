import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme_tokens.dart';

/// A nota do TMDB ao lado da estrela, de 0 a 10.
class TmdbRating extends StatelessWidget {
  const TmdbRating({required this.voteAverage, super.key});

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
