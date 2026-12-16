import 'dart:async';

import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/season.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';
import 'package:ja_vi_esse_filme/features/series/domain/repositories/series_repository.dart';

/// Repositório controlado pelo teste, como o `FakeMovieRepository`: cada
/// pedido fica pendente até o [complete] ou o [fail] (listas) e o
/// [completeDetails] ou o [failDetails] (detalhes).
class FakeSeriesRepository implements SeriesRepository {
  final List<int> requestedPages = [];
  final List<SeriesCategory> requestedCategories = [];
  final List<SearchQuery> requestedQueries = [];
  final List<int> requestedDetails = [];
  final List<Completer<PagedResult<Series>>> _pending = [];
  final List<Completer<SeriesDetails>> _pendingDetails = [];

  @override
  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  }) {
    requestedPages.add(page);
    requestedCategories.add(category);
    return _enqueue();
  }

  @override
  Future<PagedResult<Series>> search(SearchQuery query, {required int page}) {
    requestedPages.add(page);
    requestedQueries.add(query);
    return _enqueue();
  }

  final List<SeriesGenre?> requestedGenres = [];
  final List<TitleFilter> requestedFilters = [];

  @override
  Future<PagedResult<Series>> explore(
    SeriesGenre? genre,
    TitleFilter filter, {
    required int page,
  }) {
    requestedPages.add(page);
    requestedGenres.add(genre);
    requestedFilters.add(filter);
    return _enqueue();
  }

  Future<PagedResult<Series>> _enqueue() {
    final completer = Completer<PagedResult<Series>>();
    _pending.add(completer);
    return completer.future;
  }

  void complete(PagedResult<Series> page) =>
      _pending.removeAt(0).complete(page);

  void fail(Object error) => _pending.removeAt(0).completeError(error);

  @override
  Future<SeriesDetails> details(int id) {
    requestedDetails.add(id);
    final completer = Completer<SeriesDetails>();
    _pendingDetails.add(completer);
    return completer.future;
  }

  final List<(int, int)> requestedSeasons = [];
  final List<Completer<Season>> _pendingSeasons = [];

  @override
  Future<Season> season(int seriesId, int number) {
    requestedSeasons.add((seriesId, number));
    final completer = Completer<Season>();
    _pendingSeasons.add(completer);
    return completer.future;
  }

  void completeSeason(Season season) =>
      _pendingSeasons.removeAt(0).complete(season);

  void failSeason(Object error) =>
      _pendingSeasons.removeAt(0).completeError(error);

  void completeDetails(SeriesDetails details) =>
      _pendingDetails.removeAt(0).complete(details);

  void failDetails(Object error) =>
      _pendingDetails.removeAt(0).completeError(error);
}

PagedResult<Series> seriesPage({
  required int page,
  int totalPages = 3,
  int count = 2,
}) => PagedResult(
  items: [
    for (var i = 0; i < count; i++)
      Series(id: page * 100 + i, name: 'Série ${page * 100 + i}'),
  ],
  page: page,
  totalPages: totalPages,
);
