import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/explore_empty_view.dart';
import '../../../../core/widgets/title_filters_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/series.dart';
import '../formatting/series_genre_label.dart';
import '../state/explore_series_notifier.dart';
import '../widgets/paged_series_view.dart';

/// A grade de um gênero de séries, aberta pela Buscar (override `buscar.md`).
class ExploreSeriesScreen extends StatelessWidget {
  const ExploreSeriesScreen({required this.onSeriesTap, super.key});

  final ValueChanged<Series> onSeriesTap;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ExploreSeriesNotifier>();
    final l10n = AppLocalizations.of(context);
    final title = switch (notifier.genre) {
      final genre? => seriesGenreLabel(l10n, genre),
      null => l10n.genresAll,
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PagedSeriesView(
        notifier: notifier,
        onSeriesTap: onSeriesTap,
        header: TitleFiltersBar(
          // A barra muda de lugar na árvore entre um estado e outro; a chave
          // global a mantém, com o foco no filtro recém-escolhido.
          key: GlobalObjectKey(notifier),
          filter: notifier.filter,
          onChanged: notifier.applyFilter,
        ),
        empty: ExploreEmptyView(
          notifier: notifier,
          message: l10n.discoverSeriesEmpty,
          filteredMessage: l10n.exploreSeriesEmpty,
        ),
      ),
    );
  }
}
