import 'package:flutter/material.dart';

import '../../../../core/paging/paged_notifier.dart';
import '../../../../core/widgets/paged_grid_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/series.dart';
import 'series_poster.dart';
import 'series_poster_hero.dart';

/// A grade paginada de séries do Descobrir e da Buscar.
class PagedSeriesView extends StatelessWidget {
  const PagedSeriesView({
    required this.notifier,
    required this.empty,
    required this.onSeriesTap,
    this.scrollKey,
    this.header,
    super.key,
  });

  final PagedNotifier<Series> notifier;

  /// Ver [PagedGridView.scrollKey].
  final String? scrollKey;

  /// Ver [PagedGridView.header].
  final Widget? header;

  final Widget empty;

  /// Toque num pôster da grade; a tela diz para onde ele leva.
  final ValueChanged<Series> onSeriesTap;

  @override
  Widget build(BuildContext context) => PagedGridView<Series>(
    notifier: notifier,
    scrollKey: scrollKey,
    header: header,
    empty: empty,
    loadingLabel: AppLocalizations.of(context).seriesLoading,
    itemBuilder: (series) => SeriesPosterHero(
      key: ValueKey(series.id),
      seriesId: series.id,
      child: SeriesPoster(series: series, onTap: () => onSeriesTap(series)),
    ),
  );
}
