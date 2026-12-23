import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/media/media_kind.dart';
import '../../../../core/widgets/explore_empty_view.dart';
import '../../../../core/widgets/title_filters_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../streamings/presentation/widgets/my_streamings_filter.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_genre.dart';
import '../formatting/movie_genre_label.dart';
import '../state/explore_movies_notifier.dart';
import '../widgets/paged_movies_view.dart';

/// A grade de um gênero de filmes, aberta pela Buscar (override `buscar.md`).
class ExploreMoviesScreen extends StatelessWidget {
  const ExploreMoviesScreen({
    required this.onMovieTap,
    required this.onChooseStreamings,
    super.key,
  });

  final ValueChanged<Movie> onMovieTap;

  /// Abre a escolha dos serviços de streaming.
  final Future<void> Function() onChooseStreamings;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ExploreMoviesNotifier>();
    final l10n = AppLocalizations.of(context);
    final title = switch (notifier.genre) {
      final genre? => movieGenreLabel(l10n, genre),
      null => l10n.genresAll,
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PagedMoviesView(
        notifier: notifier,
        onMovieTap: onMovieTap,
        header: MyStreamingsFilter(
          // A barra muda de lugar na árvore entre um estado e outro; a chave
          // global a mantém, com o foco no filtro recém-escolhido.
          key: GlobalObjectKey(notifier),
          filter: notifier.filter,
          onChanged: notifier.applyFilter,
          onChoose: onChooseStreamings,
          builder: (chip) => TitleFiltersBar(
            kind: MediaKind.movies,
            filter: notifier.filter,
            onChanged: notifier.applyFilter,
            offersNoAnimation: notifier.genre != MovieGenre.animation,
            leading: [chip],
          ),
        ),
        empty: ExploreEmptyView(
          notifier: notifier,
          message: l10n.discoverEmpty,
          filteredMessage: l10n.exploreMoviesEmpty,
        ),
      ),
    );
  }
}
