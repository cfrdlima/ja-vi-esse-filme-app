import 'package:flutter/material.dart';

import '../../../../core/media/media_kind.dart';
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

  // O seletor passa dos filmes para as séries sem perder o foco do leitor de
  // tela nem a animação.
  final _selectorKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final selector = MediaKindSelector(
      key: _selectorKey,
      selected: _kind,
      onSelected: (kind) => setState(() => _kind = kind),
    );
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).discoverTitle)),
      body: switch (_kind) {
        MediaKind.movies => DiscoverMovies(selector: selector),
        MediaKind.series => DiscoverSeries(selector: selector),
      },
    );
  }
}
