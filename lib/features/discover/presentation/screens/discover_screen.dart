import 'package:flutter/material.dart';

import '../../../../core/widgets/media_kind_selector.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/discover_movies.dart';
import '../widgets/discover_series.dart';

/// Aba Descobrir: filmes ou séries, nunca os dois juntos (decisão 026). Lê do
/// contexto o `DiscoverNotifier` e, só quando a pessoa abre Séries, o
/// `SeriesDiscoverNotifier`.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  MediaKind _kind = MediaKind.movies;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).discoverTitle)),
    body: Column(
      children: [
        MediaKindSelector(
          selected: _kind,
          onSelected: (kind) => setState(() => _kind = kind),
        ),
        Expanded(
          child: switch (_kind) {
            MediaKind.movies => const DiscoverMovies(),
            MediaKind.series => const DiscoverSeries(),
          },
        ),
      ],
    ),
  );
}
