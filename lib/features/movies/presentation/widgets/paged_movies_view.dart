import 'package:flutter/material.dart';

import '../../../../core/paging/paged_notifier.dart';
import '../../../../core/widgets/paged_grid_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie.dart';
import 'movie_poster.dart';
import 'poster_hero.dart';

/// A grade paginada de filmes do Descobrir e da Buscar.
class PagedMoviesView extends StatelessWidget {
  const PagedMoviesView({
    required this.notifier,
    required this.empty,
    required this.onMovieTap,
    this.scrollKey,
    this.header,
    super.key,
  });

  final PagedNotifier<Movie> notifier;

  /// Ver [PagedGridView.scrollKey].
  final String? scrollKey;

  /// Ver [PagedGridView.header].
  final Widget? header;

  final Widget empty;

  /// Toque num pôster da grade; a tela diz para onde ele leva.
  final ValueChanged<Movie> onMovieTap;

  @override
  Widget build(BuildContext context) => PagedGridView<Movie>(
    notifier: notifier,
    scrollKey: scrollKey,
    header: header,
    empty: empty,
    loadingLabel: AppLocalizations.of(context).moviesLoading,
    itemBuilder: (movie) => PosterHero(
      key: ValueKey(movie.id),
      movieId: movie.id,
      child: MoviePoster(movie: movie, onTap: () => onMovieTap(movie)),
    ),
  );
}
