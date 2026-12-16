import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_message.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(movieGenreLabel(l10n, notifier.genre))),
      body: PagedMoviesView(
        notifier: notifier,
        onMovieTap: onMovieTap,
        empty: StateMessage(
          message: l10n.discoverEmpty,
          action: RetryButton.filled(onPressed: notifier.load),
        ),
      ),
    );
  }
}
