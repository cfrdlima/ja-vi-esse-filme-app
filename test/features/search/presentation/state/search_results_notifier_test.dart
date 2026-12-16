import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/search/presentation/state/search_results_notifier.dart';

import '../../../../helpers/fake_movie_repository.dart';
import '../../../../helpers/fake_series_repository.dart';

void main() {
  test('deve expor o termo da busca', () {
    final notifier = MovieSearchResultsNotifier(
      repository: FakeMovieRepository(),
      searchPeople: (_) async => const [],
      query: SearchQuery('matrix'),
    );
    addTearDown(notifier.dispose);

    expect(notifier.query, SearchQuery('matrix'));
  });

  test('deve pedir aos filmes a busca do termo recebido', () async {
    final repository = FakeMovieRepository();
    final notifier = MovieSearchResultsNotifier(
      repository: repository,
      searchPeople: (_) async => const [],
      query: SearchQuery('matrix'),
    );
    addTearDown(notifier.dispose);

    final future = notifier.load();
    repository.complete(moviePage(page: 1));
    await future;

    expect(repository.requestedQueries, [SearchQuery('matrix')]);
  });

  test('deve pedir às séries a busca do termo recebido', () async {
    final repository = FakeSeriesRepository();
    final notifier = SeriesSearchResultsNotifier(
      repository: repository,
      searchPeople: (_) async => const [],
      query: SearchQuery('dark'),
    );
    addTearDown(notifier.dispose);

    final future = notifier.load();
    repository.complete(seriesPage(page: 1));
    await future;

    expect(repository.requestedQueries, [SearchQuery('dark')]);
  });

  test('deve pedir a página seguinte dos filmes', () async {
    final repository = FakeMovieRepository();
    final notifier = MovieSearchResultsNotifier(
      repository: repository,
      searchPeople: (_) async => const [],
      query: SearchQuery('dark'),
    );
    addTearDown(notifier.dispose);
    final first = notifier.load();
    repository.complete(moviePage(page: 1, totalPages: 2));
    await first;

    final second = notifier.loadMore();
    repository.complete(moviePage(page: 2, totalPages: 2));
    await second;

    expect(repository.requestedPages, [1, 2]);
  });

  test('deve pedir a página seguinte das séries', () async {
    final repository = FakeSeriesRepository();
    final notifier = SeriesSearchResultsNotifier(
      repository: repository,
      searchPeople: (_) async => const [],
      query: SearchQuery('dark'),
    );
    addTearDown(notifier.dispose);
    final first = notifier.load();
    repository.complete(seriesPage(page: 1, totalPages: 2));
    await first;

    final second = notifier.loadMore();
    repository.complete(seriesPage(page: 2, totalPages: 2));
    await second;

    expect(repository.requestedPages, [1, 2]);
  });
}
