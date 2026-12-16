import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/media/media_kind.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_sizes.dart';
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
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoverTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(switch (_kind) {
          MediaKind.movies => AppRoutes.drawMovie,
          MediaKind.series => AppRoutes.drawSeries,
        }),
        icon: const Icon(Icons.casino_outlined),
        label: Text(l10n.tonightTitle),
      ),
      // O fim da grade ("Tentar de novo") não pode ficar debaixo do botão.
      body: Builder(
        builder: (context) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              padding: media.padding.copyWith(
                bottom: AppSizes.floatingButtonSpace,
              ),
            ),
            child: switch (_kind) {
              MediaKind.movies => DiscoverMovies(selector: selector),
              MediaKind.series => DiscoverSeries(selector: selector),
            },
          );
        },
      ),
    );
  }
}
