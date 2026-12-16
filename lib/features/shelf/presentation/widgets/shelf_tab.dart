import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/media/by_media_kind.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/shelf_mark.dart';
import '../../domain/repositories/shelf_repository.dart';
import '../../domain/repositories/title_copy_source.dart';
import '../../domain/usecases/expired_copy_renewer.dart';
import '../state/shelf_tab_notifier.dart';
import 'shelf_titles_view.dart';

/// Uma aba da Estante com o notifier dela. Fica viva no `TabBarView`, com os
/// pôsteres e a rolagem, depois da primeira vez que é aberta.
class ShelfTab extends StatefulWidget {
  const ShelfTab({
    required this.kind,
    required this.mark,
    required this.index,
    super.key,
  });

  final MediaKind kind;
  final ShelfMark mark;

  /// A posição no `TabController`, para só a aba visível ter o Hero.
  final int index;

  @override
  State<ShelfTab> createState() => _ShelfTabState();
}

class _ShelfTabState extends State<ShelfTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ChangeNotifierProvider(
      create: (context) {
        final shelf = context.read<ByMediaKind<ShelfRepository>>().of(
          widget.kind,
        );
        final source = context.read<ByMediaKind<TitleCopySource>>().of(
          widget.kind,
        );
        return ShelfTabNotifier(
          watchPage: (limit) => shelf.watchShelf(widget.mark, limit: limit),
          account: context.read<AuthRepository>().authStateChanges,
          newRenewer: () => ExpiredCopyRenewer(
            shelf: shelf,
            source: source,
            now: () => DateTime.now().toUtc(),
          ),
        );
      },
      child: ShelfTabView(
        kind: widget.kind,
        mark: widget.mark,
        index: widget.index,
      ),
    );
  }
}

/// Os 4 estados de uma aba (override `estante.md`).
class ShelfTabView extends StatelessWidget {
  const ShelfTabView({
    required this.kind,
    required this.mark,
    required this.index,
    super.key,
  });

  final MediaKind kind;
  final ShelfMark mark;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = DefaultTabController.of(context);
    return ShelfTitlesView(
      kind: kind,
      emptyMessage: _emptyMessage(l10n, kind, mark),
      scrollKey: 'estante-${kind.name}-${mark.name}',
      // O mesmo título pode estar em duas abas vivas, e os Detalhes esperam
      // a tag do pôster dele: só a aba visível tem o Hero.
      heroListenable: tabs,
      withHero: () => tabs.index == index,
      detailsPath: (titleId) => switch (kind) {
        MediaKind.movies => AppRoutes.movieDetails(AppRoutes.shelf, titleId),
        MediaKind.series => AppRoutes.seriesDetails(AppRoutes.shelf, titleId),
      },
    );
  }

  static String _emptyMessage(
    AppLocalizations l10n,
    MediaKind kind,
    ShelfMark mark,
  ) => switch ((kind, mark)) {
    (MediaKind.movies, ShelfMark.watched) => l10n.shelfMoviesEmptyWatched,
    (MediaKind.movies, ShelfMark.watchlist) => l10n.shelfMoviesEmptyWatchlist,
    (MediaKind.movies, ShelfMark.favorite) => l10n.shelfMoviesEmptyFavorite,
    (MediaKind.series, ShelfMark.watched) => l10n.shelfSeriesEmptyWatched,
    (MediaKind.series, ShelfMark.watchlist) => l10n.shelfSeriesEmptyWatchlist,
    (MediaKind.series, ShelfMark.favorite) => l10n.shelfSeriesEmptyFavorite,
  };
}
