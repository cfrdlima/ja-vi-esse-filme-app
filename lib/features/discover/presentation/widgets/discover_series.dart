import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/paged_grid_view.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../series/domain/entities/series.dart';
import '../../../series/domain/entities/series_category.dart';
import '../../../series/presentation/state/series_discover_notifier.dart';
import '../../../series/presentation/widgets/series_poster.dart';
import '../../../series/presentation/widgets/series_poster_hero.dart';
import 'category_selector.dart';
import 'discover_layout.dart';

/// As séries do Descobrir: os chips e a grade da categoria escolhida.
class DiscoverSeries extends StatelessWidget {
  const DiscoverSeries({required this.selector, super.key});

  /// O seletor "Filmes | Séries", que fica acima dos chips.
  final Widget selector;

  @override
  Widget build(BuildContext context) {
    final discover = context.watch<SeriesDiscoverNotifier>();
    final list = discover.current;
    final l10n = AppLocalizations.of(context);
    return DiscoverLayout(
      header: Column(
        children: [
          selector,
          CategorySelector(
            categories: SeriesCategory.values,
            selected: discover.category,
            labelOf: (category) => switch (category) {
              SeriesCategory.trending => l10n.categoryTrending,
              SeriesCategory.onTheAir => l10n.categoryOnTheAir,
              SeriesCategory.topRated => l10n.categoryTopRated,
            },
            onSelected: discover.select,
          ),
        ],
      ),
      gridBuilder: (scrollingHeader) => ListenableBuilder(
        listenable: list,
        builder: (_, _) => PagedGridView<Series>(
          key: ValueKey(list.category),
          notifier: list,
          // Com o cabeçalho rolando junto, cada lista abre no topo, e ele
          // continua à vista depois do toque num chip.
          // O prefixo separa a rolagem da dos filmes da mesma categoria.
          scrollKey: scrollingHeader == null
              ? 'discover-series-${list.category.name}'
              : null,
          header: scrollingHeader,
          loadingLabel: l10n.seriesLoading,
          itemBuilder: (series) => SeriesPosterHero(
            key: ValueKey(series.id),
            seriesId: series.id,
            child: SeriesPoster(
              series: series,
              onTap: () => context.go(
                AppRoutes.seriesDetails(AppRoutes.discover, series.id),
                extra: series,
              ),
            ),
          ),
          empty: StateMessage(
            message: l10n.discoverSeriesEmpty,
            action: RetryButton.filled(onPressed: list.load),
          ),
        ),
      ),
    );
  }
}
