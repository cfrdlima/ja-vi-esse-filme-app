import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/media/by_media_kind.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/filter_chip_menu.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/shelf_mark.dart';
import '../../domain/repositories/shelf_repository.dart';
import '../../domain/repositories/title_copy_source.dart';
import '../../domain/usecases/expired_copy_renewer.dart';
import '../state/shelf_tab_notifier.dart';
import '../state/shelf_tab_state.dart';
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
          watchRated: widget.mark == ShelfMark.watched
              ? (minimum, limit) => shelf.watchRated(minimum, limit: limit)
              : null,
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
    final notifier = context.watch<ShelfTabNotifier>();
    final minimum = notifier.minimumRating;
    final grid = ShelfTitlesView(
      kind: kind,
      emptyMessage: minimum == null
          ? _emptyMessage(l10n, kind, mark)
          : switch (kind) {
              MediaKind.movies => l10n.shelfMoviesEmptyRated,
              MediaKind.series => l10n.shelfSeriesEmptyRated,
            },
      emptyAction: minimum == null
          ? null
          : FilledButton(
              onPressed: () => notifier.showRatedFrom(null),
              child: Text(l10n.filterClear),
            ),
      cappedMessage: minimum == null
          ? null
          : l10n.shelfRatedCapped(ShelfTabNotifier.maxLimit),
      scrollKey:
          'estante-${kind.name}-${mark.name}-${minimum?.halfStars ?? 'tudo'}',
      // O mesmo título pode estar em duas abas vivas, e os Detalhes esperam
      // a tag do pôster dele: só a aba visível tem o Hero.
      heroListenable: tabs,
      withHero: () => tabs.index == index,
      detailsPath: (titleId) => switch (kind) {
        MediaKind.movies => AppRoutes.movieDetails(AppRoutes.shelf, titleId),
        MediaKind.series => AppRoutes.seriesDetails(AppRoutes.shelf, titleId),
      },
    );
    if (mark != ShelfMark.watched) return grid;
    // Sem nada para filtrar, o chip só atrapalharia.
    final showsFilter = minimum != null || notifier.state is ShelfTabReady;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showsFilter)
          _MyRatingFilter(
            selected: minimum,
            onSelected: notifier.showRatedFrom,
          ),
        // Com chave, para o chip que aparece não recriar a grade.
        Expanded(key: const ValueKey('grade'), child: grid),
      ],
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

/// O filtro pela nota que a própria pessoa deu (override `estante.md`).
class _MyRatingFilter extends StatelessWidget {
  const _MyRatingFilter({required this.selected, required this.onSelected});

  final Rating? selected;
  final ValueChanged<Rating?> onSelected;

  static final _fiveStars = Rating(Rating.maxHalfStars);
  static final _anyRating = Rating(1);
  static final _options = [_fiveStars, Rating(8), Rating(6), _anyRating];

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.sm, spacing.md, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FilterChipMenu<Rating>(
          title: l10n.diaryRatingLabel,
          anyLabel: l10n.myRatingFilterOff,
          options: _options,
          selected: selected,
          labelOf: (rating) => _labelOf(l10n, rating),
          onSelected: onSelected,
        ),
      ),
    );
  }

  static String _labelOf(AppLocalizations l10n, Rating rating) {
    if (rating == _fiveStars) return l10n.myRatingFive;
    if (rating == _anyRating) return l10n.myRatingAny;
    return l10n.myRatingAtLeast(rating.halfStars ~/ 2);
  }
}
