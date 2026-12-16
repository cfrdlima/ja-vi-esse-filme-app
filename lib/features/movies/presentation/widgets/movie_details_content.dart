import 'package:flutter/material.dart';

import '../../../../core/details/cast_member.dart';
import '../../../../core/details/details_content.dart';
import '../../../../core/details/recommended_card.dart';
import '../../../../core/l10n/runtime_format.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shelf/domain/entities/title_copy.dart';
import '../../../shelf/presentation/widgets/shelf_marks_section.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import 'movie_poster.dart';
import 'poster_hero.dart';
import 'saga_section.dart';

/// Sucesso dos detalhes do filme, com as marcas da Estante.
class MovieDetailsContent extends StatelessWidget {
  const MovieDetailsContent({
    required this.details,
    required this.onMovieTap,
    required this.onCastTap,
    this.posterKey,
    super.key,
  });

  final MovieDetails details;
  final ValueChanged<Movie> onMovieTap;
  final ValueChanged<CastMember> onCastTap;

  /// Ver `DetailsScaffold`: é a mesma chave do skeleton.
  final Key? posterKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = details.title.isEmpty ? l10n.movieUntitled : details.title;
    return DetailsContent(
      details: details,
      title: title,
      onCastTap: onCastTap,
      poster: PosterHero(
        key: posterKey,
        movieId: details.id,
        child: MoviePoster.labeled(
          posterPath: details.posterPath,
          label: l10n.detailsPosterOf(title),
        ),
      ),
      facts: [
        if (details.releaseDate case final date?) l10n.releaseDate(date),
        if (details.runtime case final runtime?) formatRuntime(l10n, runtime),
      ],
      marks: TitleCopy.canCopy(titleId: details.id, title: details.title)
          ? ShelfMarksSection(
              kind: MediaKind.movies,
              titleId: details.id,
              title: details.title,
              posterPath: details.posterPath,
            )
          : null,
      parts: switch (details.collectionId) {
        final collectionId? => SagaSection(
          collectionId: collectionId,
          movieId: details.id,
          onMovieTap: onMovieTap,
        ),
        null => null,
      },
      recommended: [
        for (final movie in details.recommended)
          RecommendedCard(
            key: ValueKey(movie.id),
            title: movie.title.isEmpty ? l10n.movieUntitled : movie.title,
            poster: MoviePoster(movie: movie),
            onTap: () => onMovieTap(movie),
          ),
      ],
    );
  }
}
