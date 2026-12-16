import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_state.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/state/explore_movies_notifier.dart';

import '../../helpers/fake_movie_repository.dart';

void main() {
  const brazil = TitleFilter(country: OriginCountry.brazil);
  late FakeMovieRepository repository;
  late ExploreMoviesNotifier notifier;

  setUp(() {
    repository = FakeMovieRepository();
    notifier = ExploreMoviesNotifier(repository: repository, genre: null);
  });

  tearDown(() => notifier.dispose());

  test('trocar o filtro deve pedir a primeira página de novo', () async {
    unawaited(notifier.load());
    repository.complete(moviePage(page: 1));
    await pumpEventQueue();

    unawaited(notifier.applyFilter(brazil));

    expect(
      [repository.requestedPages, notifier.state],
      [
        [1, 1],
        isA<PagedLoading<Movie>>(),
      ],
    );
  });

  test('a resposta do filtro antigo deve ser descartada', () async {
    unawaited(notifier.load());
    unawaited(notifier.applyFilter(brazil));

    repository.complete(moviePage(page: 1));
    await pumpEventQueue();

    expect(notifier.state, isA<PagedLoading<Movie>>());
  });

  test(
    'a falha do filtro antigo não deve liberar um pedido repetido',
    () async {
      unawaited(notifier.load());
      unawaited(notifier.applyFilter(brazil));
      repository.fail(const NetworkFailure());
      await pumpEventQueue();

      unawaited(notifier.load());

      expect(repository.requestedFilters, const [TitleFilter(), brazil]);
    },
  );

  test('o mesmo filtro não deve pedir de novo', () async {
    unawaited(notifier.load());

    unawaited(notifier.applyFilter(const TitleFilter()));

    expect(repository.requestedPages, [1]);
  });

  test('a próxima página deve manter o filtro', () async {
    unawaited(notifier.applyFilter(brazil));
    repository.complete(moviePage(page: 1, totalPages: 3));
    await pumpEventQueue();

    unawaited(notifier.loadMore());

    expect(
      [repository.requestedPages, repository.requestedFilters],
      [
        [1, 2],
        [brazil, brazil],
      ],
    );
  });
}
