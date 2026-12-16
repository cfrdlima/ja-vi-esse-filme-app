import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_message.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(seriesGenreLabel(l10n, notifier.genre))),
      body: PagedSeriesView(
        notifier: notifier,
        onSeriesTap: onSeriesTap,
        empty: StateMessage(
          message: l10n.discoverSeriesEmpty,
          action: RetryButton.filled(onPressed: notifier.load),
        ),
      ),
    );
  }
}
