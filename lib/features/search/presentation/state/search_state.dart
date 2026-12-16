import '../../../../core/media/media_kind.dart';
import 'search_results_notifier.dart';

/// O que a aba Buscar mostra para o termo digitado.
sealed class SearchState {
  const SearchState();
}

/// Sem termo ou com um termo curto demais: nada foi pedido.
final class SearchIdle extends SearchState {
  const SearchIdle();
}

/// O termo passou do máximo e não vai ao TMDB.
final class SearchTooLong extends SearchState {
  const SearchTooLong();
}

/// Um termo espera o fim de um 429 sem lista para mostrar: a pessoa trocou
/// entre filmes e séries, ou apagou e digitou de novo. A busca abre sozinha
/// quando a espera acaba.
final class SearchWaiting extends SearchState {
  const SearchWaiting();
}

/// Uma busca aberta; os estados da lista ficam em [results].
sealed class SearchActive extends SearchState {
  const SearchActive();

  MediaKind get kind;
  SearchResultsNotifier<Object> get results;
}

final class MovieSearchActive extends SearchActive {
  const MovieSearchActive(this.results);

  @override
  MediaKind get kind => MediaKind.movies;

  @override
  final MovieSearchResultsNotifier results;
}

final class SeriesSearchActive extends SearchActive {
  const SeriesSearchActive(this.results);

  @override
  MediaKind get kind => MediaKind.series;

  @override
  final SeriesSearchResultsNotifier results;
}
