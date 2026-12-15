import 'package:flutter/material.dart';

import '../../../../core/details/details_skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie.dart';
import 'movie_poster.dart';
import 'poster_hero.dart';

/// Carregando dos detalhes do filme. Com o [preview] vindo da grade, o pôster
/// de verdade já aparece no lugar.
class MovieDetailsSkeleton extends StatelessWidget {
  const MovieDetailsSkeleton({this.preview, this.posterKey, super.key});

  final Movie? preview;

  /// Ver `DetailsScaffold`: é a mesma chave do conteúdo.
  final Key? posterKey;

  @override
  Widget build(BuildContext context) => DetailsSkeleton(
    label: AppLocalizations.of(context).movieDetailsLoading,
    poster: switch (preview) {
      final preview? => PosterHero(
        key: posterKey,
        movieId: preview.id,
        child: MoviePoster(movie: preview),
      ),
      null => null,
    },
  );
}
