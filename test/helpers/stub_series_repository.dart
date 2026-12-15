import 'package:ja_vi_esse_filme/core/paging/paged_result.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';
import 'package:ja_vi_esse_filme/features/series/domain/repositories/series_repository.dart';

/// Responde na hora com uma página única de [series], como o
/// `StubMovieRepository`.
class StubSeriesRepository implements SeriesRepository {
  StubSeriesRepository({this.series = const []});

  final List<Series> series;

  @override
  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  }) async => PagedResult(items: series, page: 1, totalPages: 1);

  @override
  Future<SeriesDetails> details(int id) async =>
      SeriesDetails(id: id, title: 'Série $id', overview: '');
}
