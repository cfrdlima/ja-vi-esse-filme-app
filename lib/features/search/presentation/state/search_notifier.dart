import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/retry_wait.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/paging/paged_state.dart';
import '../../../../core/search/search_query.dart';
import '../../../movies/domain/repositories/movie_repository.dart';
import '../../../people/domain/entities/person_summary.dart';
import '../../../people/domain/repositories/person_repository.dart';
import '../../../series/domain/repositories/series_repository.dart';
import 'search_results_notifier.dart';
import 'search_state.dart';

export 'search_state.dart';

/// Termo da aba Buscar, um só para filmes e séries (decisão 026). Cada termo
/// novo, ou a troca entre filmes e séries, abre uma lista de resultados própria
/// e descarta a anterior, e com ela qualquer resposta atrasada.
/// Nada do que é buscado fica guardado no aparelho.
class SearchNotifier extends ChangeNotifier {
  SearchNotifier({
    required this._movieRepository,
    required this._seriesRepository,
    required this._personRepository,
  });

  /// Espera depois da última tecla, para não pedir uma busca por letra.
  static const debounce = Duration(milliseconds: 400);

  final MovieRepository _movieRepository;
  final SeriesRepository _seriesRepository;
  final PersonRepository _personRepository;

  MediaKind _kind = MediaKind.movies;
  MediaKind get kind => _kind;

  /// O texto do campo, buscado do outro lado quando a pessoa troca.
  String _text = '';

  SearchState _state = const SearchIdle();
  SearchState get state => _state;

  /// As pessoas com o nome buscado, as mesmas para filmes e séries. Elas são
  /// um extra dos títulos: enquanto carregam ou se falharem, não há ninguém.
  List<PersonSummary> _people = const [];
  List<PersonSummary> get people => _people;

  /// O termo de [people], para a resposta de um termo antigo ser descartada.
  SearchQuery? _peopleQuery;

  Timer? _debounceTimer;

  /// Corre enquanto vale a espera pedida por um 429. Um termo novo não pode
  /// furar o `Retry-After` só porque abre uma lista nova.
  Timer? _rateLimitTimer;

  /// O último termo pedido durante a espera, aberto quando ela acaba.
  SearchQuery? _waitingQuery;

  /// O 429 que abriu a espera atual, para a mesma falha não abrir outra.
  Failure? _rateLimit;

  /// Texto do campo a cada tecla. Termo inválido muda o estado na hora; termo
  /// válido abre a busca depois do [debounce].
  void onQueryChanged(String text) {
    _text = text;
    _debounceTimer?.cancel();
    // O termo que esperava o 429 deixou de ser o do campo.
    _waitingQuery = null;
    _withValid(text, (query) {
      _debounceTimer = Timer(debounce, () => _open(query));
    });
  }

  /// "Buscar" do teclado: abre a busca na hora, sem o [debounce].
  void submit(String text) {
    _text = text;
    _debounceTimer?.cancel();
    _waitingQuery = null;
    _withValid(text, _open);
  }

  /// Botão de limpar: volta ao estado inicial.
  void clear() {
    _text = '';
    _debounceTimer?.cancel();
    _waitingQuery = null;
    _show(const SearchIdle());
  }

  /// Troca entre filmes e séries e busca na hora o termo do campo.
  void select(MediaKind kind) {
    if (kind == _kind) return;
    _kind = kind;
    _debounceTimer?.cancel();
    _waitingQuery = null;
    final previous = _state;
    _withValid(_text, _open);
    // Sem termo para buscar, o estado é o mesmo, mas o seletor mudou.
    if (identical(previous, _state)) notifyListeners();
  }

  /// Chama [open] com o termo válido que ainda não está na tela. Termo
  /// inválido só troca o estado.
  void _withValid(String text, void Function(SearchQuery) open) {
    final SearchQuery query;
    try {
      query = SearchQuery(text);
    } on InvalidSearchQuery catch (invalid) {
      _show(switch (invalid.reason) {
        InvalidSearchQueryReason.tooShort => const SearchIdle(),
        InvalidSearchQueryReason.tooLong => const SearchTooLong(),
      });
      return;
    }
    if (_state case SearchActive(
      :final kind,
      :final results,
    ) when kind == _kind && results.query == query) {
      return;
    }
    open(query);
  }

  void _open(SearchQuery query) {
    if (_rateLimitTimer?.isActive ?? false) {
      _waitingQuery = query;
      // Só a lista do lado escolhido pode ficar na tela: ela já mostra o erro
      // com a contagem.
      if (_state case SearchActive(:final kind) when kind == _kind) return;
      _show(const SearchWaiting());
      return;
    }
    final samePeople = query == _peopleQuery;
    if (!samePeople) _forgetPeople();
    final active = _createSearch(query);
    final results = active.results..addListener(_watchRateLimit);
    _show(active);
    // A lista guarda o resultado, inclusive a falha, no estado.
    unawaited(results.load());
    if (!samePeople) unawaited(_searchPeople(query));
  }

  Future<void> _searchPeople(SearchQuery query) async {
    _peopleQuery = query;
    try {
      final people = await _personRepository.search(query);
      if (_peopleQuery != query) return;
      _people = people;
      notifyListeners();
    } on Exception {
      // Os títulos têm o próprio erro; dois avisos da mesma queda confundem.
    }
  }

  void _forgetPeople() {
    _people = const [];
    _peopleQuery = null;
  }

  SearchActive _createSearch(SearchQuery query) => switch (_kind) {
    MediaKind.movies => MovieSearchActive(
      MovieSearchResultsNotifier(repository: _movieRepository, query: query),
    ),
    MediaKind.series => SeriesSearchActive(
      SeriesSearchResultsNotifier(repository: _seriesRepository, query: query),
    ),
  };

  /// Abre a espera quando a lista mostrada recebe um 429 com `Retry-After`,
  /// na primeira página ou na seguinte.
  void _watchRateLimit() {
    if (_state case SearchActive(:final results)) {
      if (_rateLimitOf(results.state) case final failure?
          when !identical(failure, _rateLimit)) {
        _startRateLimitWait(failure);
      }
    }
  }

  RateLimitFailure? _rateLimitOf(PagedState<Object> state) => switch (state) {
    PagedError(failure: final RateLimitFailure failure) => failure,
    PagedLoaded(
      nextPage: NextPageFailed(failure: final RateLimitFailure failure),
    ) =>
      failure,
    _ => null,
  };

  void _startRateLimitWait(RateLimitFailure failure) {
    final wait = retryWaitOf(failure);
    if (wait <= Duration.zero) return;
    _rateLimit = failure;
    _rateLimitTimer?.cancel();
    _rateLimitTimer = Timer(
      wait > maxRetryWait ? maxRetryWait : wait,
      _openWaitingQuery,
    );
  }

  void _openWaitingQuery() {
    final query = _waitingQuery;
    _waitingQuery = null;
    if (query != null) _open(query);
  }

  /// Troca o estado e descarta a lista anterior.
  void _show(SearchState state) {
    // Os estados sem lista são `const`, então repetir um deles (cada tecla de
    // um termo curto) é o mesmo objeto e não notifica de novo.
    if (identical(state, _state)) return;
    if (state is! SearchActive) _forgetPeople();
    final previous = _state;
    _state = state;
    if (previous is SearchActive) previous.results.dispose();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _rateLimitTimer?.cancel();
    _forgetPeople();
    if (_state case SearchActive(:final results)) results.dispose();
    super.dispose();
  }
}
