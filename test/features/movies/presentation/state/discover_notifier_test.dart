import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_category.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/state/discover_notifier.dart';

import '../../../../helpers/fake_movie_repository.dart';

void main() {
  late FakeMovieRepository repository;
  late DiscoverNotifier discover;

  setUp(() {
    repository = FakeMovieRepository();
    discover = DiscoverNotifier(repository: repository);
  });

  tearDown(() => discover.dispose());

  test('deve começar em alta', () {
    expect(discover.category, MovieCategory.trending);
  });

  test('deve carregar os em alta ao ser criado', () {
    expect(repository.requestedCategories, [MovieCategory.trending]);
  });

  test('deve carregar a categoria escolhida', () {
    discover.select(MovieCategory.nowPlaying);

    expect(repository.requestedCategories.last, MovieCategory.nowPlaying);
  });

  test('deve mostrar a lista da categoria escolhida', () {
    discover.select(MovieCategory.topRated);

    expect(discover.current.category, MovieCategory.topRated);
  });

  test('não deve recarregar uma categoria já aberta', () {
    discover
      ..select(MovieCategory.trending)
      ..select(MovieCategory.topRated)
      ..select(MovieCategory.trending);

    expect(repository.requestedCategories, [
      MovieCategory.trending,
      MovieCategory.topRated,
    ]);
  });

  test('deve manter a lista de cada categoria entre as trocas', () {
    discover.select(MovieCategory.trending);
    final trending = discover.current;

    discover
      ..select(MovieCategory.nowPlaying)
      ..select(MovieCategory.trending);

    expect(discover.current, same(trending));
  });

  test('deve notificar ao trocar de categoria', () {
    var notifications = 0;
    discover.addListener(() => notifications++);

    discover.select(MovieCategory.topRated);

    expect(notifications, 1);
  });

  test('não deve notificar ao escolher a categoria já mostrada', () {
    discover.select(MovieCategory.trending);
    var notifications = 0;
    discover.addListener(() => notifications++);

    discover.select(MovieCategory.trending);

    expect(notifications, 0);
  });

  test('deve descartar as listas ao ser descartado', () {
    final own = DiscoverNotifier(repository: repository);
    final list = own.current;

    own.dispose();

    expect(() => list.addListener(() {}), throwsFlutterError);
  });
}
