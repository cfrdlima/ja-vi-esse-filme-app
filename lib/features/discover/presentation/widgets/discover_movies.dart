import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../movies/domain/entities/movie_category.dart';
import '../../../movies/presentation/state/discover_notifier.dart';
import '../../../movies/presentation/widgets/paged_movies_view.dart';
import 'category_selector.dart';
import 'discover_layout.dart';

/// Os filmes do Descobrir: os chips e a grade da categoria escolhida.
class DiscoverMovies extends StatelessWidget {
  const DiscoverMovies({required this.selector, super.key});

  /// O seletor "Filmes | Séries", que fica acima dos chips.
  final Widget selector;

  @override
  Widget build(BuildContext context) {
    final discover = context.watch<DiscoverNotifier>();
    final list = discover.current;
    final l10n = AppLocalizations.of(context);
    return DiscoverLayout(
      header: Column(
        children: [
          selector,
          CategorySelector(
            categories: MovieCategory.values,
            selected: discover.category,
            labelOf: (category) => switch (category) {
              MovieCategory.trending => l10n.categoryTrending,
              MovieCategory.nowPlaying => l10n.categoryNowPlaying,
              MovieCategory.upcoming => l10n.categoryUpcoming,
              MovieCategory.topRated => l10n.categoryTopRated,
            },
            onSelected: discover.select,
          ),
        ],
      ),
      gridBuilder: (scrollingHeader) => ListenableBuilder(
        listenable: list,
        builder: (_, _) => PagedMoviesView(
          key: ValueKey(list.category),
          notifier: list,
          // Com o cabeçalho rolando junto, cada lista abre no topo, e ele
          // continua à vista depois do toque num chip.
          // A rolagem de cada categoria fica no PageStorage da rota, e
          // voltar a uma categoria volta ao mesmo ponto.
          scrollKey: scrollingHeader == null
              ? 'discover-${list.category.name}'
              : null,
          header: scrollingHeader,
          onMovieTap: (movie) => context.go(
            AppRoutes.movieDetails(AppRoutes.discover, movie.id),
            extra: movie,
          ),
          empty: StateMessage(
            message: l10n.discoverEmpty,
            action: RetryButton.filled(onPressed: list.load),
          ),
        ),
      ),
    );
  }
}
