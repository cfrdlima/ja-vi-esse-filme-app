import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/details/cast_member.dart';
import '../../../../core/details/details_scaffold.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import '../state/movie_details_notifier.dart';
import '../widgets/movie_details_content.dart';
import '../widgets/movie_details_skeleton.dart';

/// Detalhes de um filme, numa rota dentro da aba que o abriu.
class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({
    required this.onRecommendedTap,
    required this.onCastTap,
    this.preview,
    super.key,
  });

  /// O filme tocado em "Recomendados".
  final ValueChanged<Movie> onRecommendedTap;

  /// A pessoa tocada no elenco.
  final ValueChanged<CastMember> onCastTap;

  /// O filme tocado na grade, para o pôster aparecer antes dos detalhes.
  final Movie? preview;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<MovieDetailsNotifier>();
    final l10n = AppLocalizations.of(context);
    return DetailsScaffold<MovieDetails>(
      state: notifier.state,
      titleOf: (details) => details.title,
      untitledLabel: l10n.movieUntitled,
      notFoundMessage: l10n.movieNotFound,
      onRetry: notifier.load,
      skeletonBuilder: (posterKey) =>
          MovieDetailsSkeleton(preview: preview, posterKey: posterKey),
      contentBuilder: (details, posterKey) => MovieDetailsContent(
        details: details,
        posterKey: posterKey,
        onRecommendedTap: onRecommendedTap,
        onCastTap: onCastTap,
      ),
    );
  }
}
