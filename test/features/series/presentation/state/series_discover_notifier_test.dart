import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_state.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_category.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/state/series_discover_notifier.dart';

import '../../../../helpers/fake_series_repository.dart';

void main() {
  late FakeSeriesRepository repository;
  late SeriesDiscoverNotifier discover;

  setUp(() {
    repository = FakeSeriesRepository();
    discover = SeriesDiscoverNotifier(repository: repository);
  });

  tearDown(() => discover.dispose());

  test('deve carregar as em alta ao ser criado', () {
    expect(repository.requestedCategories, [SeriesCategory.trending]);
  });

  test('deve carregar a categoria escolhida', () {
    discover.select(SeriesCategory.onTheAir);

    expect(repository.requestedCategories.last, SeriesCategory.onTheAir);
  });

  test('deve manter a lista de cada categoria entre as trocas', () {
    final trending = discover.current;

    discover
      ..select(SeriesCategory.topRated)
      ..select(SeriesCategory.trending);

    expect(discover.current, same(trending));
  });

  test('deve tirar a série repetida entre as páginas', () async {
    repository.complete(seriesPage(page: 1));
    await pumpEventQueue();
    final more = discover.current.loadMore();
    repository.complete(seriesPage(page: 1));
    await more;

    final state = discover.current.state as PagedLoaded<Series>;
    expect(state.items.map((series) => series.id), [100, 101]);
  });

  test('deve descartar as listas ao ser descartado', () {
    final own = SeriesDiscoverNotifier(repository: repository);
    final list = own.current;

    own.dispose();

    expect(() => list.addListener(() {}), throwsFlutterError);
  });
}
