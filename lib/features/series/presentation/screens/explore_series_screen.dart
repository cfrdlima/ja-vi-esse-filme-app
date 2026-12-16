import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/explore/title_filter.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_message.dart';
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
          filter: notifier.filter,
          onChanged: notifier.applyFilter,
        ),
        empty: notifier.filter.isEmpty
            ? StateMessage(
                message: l10n.discoverSeriesEmpty,
                action: RetryButton.filled(onPressed: notifier.load),
              )
            // Pedir de novo daria o mesmo vazio: a saída é afrouxar o filtro.
            : StateMessage(
                message: l10n.exploreSeriesEmpty,
                action: FilledButton(
                  onPressed: () => notifier.applyFilter(const TitleFilter()),
                  child: Text(l10n.filterClear),
                ),
              ),
      ),
    );
  }
}
