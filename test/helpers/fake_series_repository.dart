import 'dart:async';

import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';
import 'package:ja_vi_esse_filme/features/series/domain/repositories/series_repository.dart';

/// Repositório controlado pelo teste, como o `FakeMovieRepository`: cada
/// pedido fica pendente até o [complete] ou o [fail].
class FakeSeriesRepository implements SeriesRepository {
  final List<int> requestedPages = [];
  final List<SeriesCategory> requestedCategories = [];
  final List<Completer<PagedResult<Series>>> _pending = [];

  @override
  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  }) {
    requestedPages.add(page);
    requestedCategories.add(category);
    final completer = Completer<PagedResult<Series>>();
    _pending.add(completer);
    return completer.future;
  }

  void complete(PagedResult<Series> page) =>
      _pending.removeAt(0).complete(page);

  void fail(Object error) => _pending.removeAt(0).completeError(error);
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
