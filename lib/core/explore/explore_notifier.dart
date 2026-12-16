import '../paging/paged_notifier.dart';
import 'title_filter.dart';

/// Uma lista paginada que a pessoa estreita com um [TitleFilter].
abstract class ExploreNotifier<T> extends PagedNotifier<T> {
  TitleFilter _filter = const TitleFilter();
  TitleFilter get filter => _filter;

  /// Pede a lista de novo com o [filter]. A resposta do filtro anterior que
  /// ainda estiver a caminho é descartada.
  Future<void> applyFilter(TitleFilter filter) async {
    if (filter == _filter) return;
    _filter = filter;
    await restart();
  }
}
