import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/explore/title_filter.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../core/widgets/title_filters_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie.dart';
import '../formatting/movie_genre_label.dart';
import '../state/explore_movies_notifier.dart';
import '../widgets/paged_movies_view.dart';

/// A grade de um gênero de filmes, aberta pela Buscar (override `buscar.md`).
class ExploreMoviesScreen extends StatelessWidget {
  const ExploreMoviesScreen({required this.onMovieTap, super.key});

  final ValueChanged<Movie> onMovieTap;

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
        header: TitleFiltersBar(
          filter: notifier.filter,
          onChanged: notifier.applyFilter,
        ),
        empty: notifier.filter.isEmpty
            ? StateMessage(
                message: l10n.discoverEmpty,
                action: RetryButton.filled(onPressed: notifier.load),
              )
            // Pedir de novo daria o mesmo vazio: a saída é afrouxar o filtro.
            : StateMessage(
                message: l10n.exploreMoviesEmpty,
                action: FilledButton(
                  onPressed: () => notifier.applyFilter(const TitleFilter()),
                  child: Text(l10n.filterClear),
                ),
              ),
      ),
    );
  }
}
