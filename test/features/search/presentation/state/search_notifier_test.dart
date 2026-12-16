import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/core/paging/paged_state.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person_summary.dart';
import 'package:ja_vi_esse_filme/features/search/presentation/state/search_notifier.dart';
import 'package:ja_vi_esse_filme/features/search/presentation/state/search_results_notifier.dart';

import '../../../../helpers/fake_movie_repository.dart';
import '../../../../helpers/fake_person_repository.dart';
import '../../../../helpers/fake_series_repository.dart';

void main() {
  late FakeMovieRepository repository;
  late FakeSeriesRepository seriesRepository;
  late FakePersonRepository personRepository;

  setUp(() {
    repository = FakeMovieRepository();
    seriesRepository = FakeSeriesRepository();
    personRepository = FakePersonRepository();
  });

  /// Roda [body] com o relógio falso e descarta o notifier no fim.
  void withNotifier(void Function(SearchNotifier, FakeAsync) body) {
    fakeAsync((async) {
      final notifier = SearchNotifier(
        movieRepository: repository,
        seriesRepository: seriesRepository,
        personRepository: personRepository,
      );
      body(notifier, async);
      notifier.dispose();
      async.flushMicrotasks();
    });
  }

  SearchResultsNotifier<Object> resultsOf(SearchNotifier notifier) =>
      (notifier.state as SearchActive).results;

  test('deve esperar 400 ms depois da última tecla', () {
    expect(SearchNotifier.debounce, const Duration(milliseconds: 400));
  });

  test('deve começar no estado inicial', () {
    withNotifier((notifier, _) {
      expect(notifier.state, isA<SearchIdle>());
    });
  });

  group('debounce', () {
    test('não deve pedir antes do fim da espera', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce - const Duration(milliseconds: 1));

        expect(repository.requestedQueries, isEmpty);
      });
    });

    test('deve pedir o termo no fim da espera', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('deve recomeçar a espera a cada tecla e pedir só o último termo', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('ma');
        async.elapse(const Duration(milliseconds: 300));
        notifier.onQueryChanged('mat');
        async.elapse(const Duration(milliseconds: 300));
        notifier.onQueryChanged('matr');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, [SearchQuery('matr')]);
      });
    });

    test('deve abrir a busca do termo no fim da espera', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        expect(resultsOf(notifier).query, SearchQuery('matrix'));
      });
    });

    test('deve notificar quando abre a busca', () {
      withNotifier((notifier, async) {
        var notified = 0;
        notifier.addListener(() => notified++);

        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        expect(notified, 1);
      });
    });
  });

  group('termo inválido', () {
    test('não deve pedir um termo curto', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged(' a ');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, isEmpty);
      });
    });

    test('deve voltar ao inicial na hora quando o termo fica curto', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        notifier.onQueryChanged('m');

        expect(notifier.state, isA<SearchIdle>());
      });
    });

    test('deve cancelar a espera quando o termo fica curto', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        notifier.onQueryChanged('m');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, isEmpty);
      });
    });

    test('deve avisar na hora que o termo passou do máximo', () {
      withNotifier((notifier, _) {
        notifier.onQueryChanged('a' * (SearchQuery.maxLength + 1));

        expect(notifier.state, isA<SearchTooLong>());
      });
    });

    test('não deve pedir um termo longo demais', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('a' * (SearchQuery.maxLength + 1));
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, isEmpty);
      });
    });
  });

  group('termo repetido', () {
    test('não deve pedir de novo o termo já mostrado', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);
        notifier.onQueryChanged('matrix ');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('deve cancelar a espera ao voltar para o termo já mostrado', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);
        notifier.onQueryChanged('matrix reloaded');
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });
  });

  group('termo novo', () {
    test('deve descartar a resposta atrasada do termo anterior', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);
        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);

        repository.complete(moviePage(page: 1)); // resposta de "matrix"
        async.flushMicrotasks();

        // A tela continua no termo novo, ainda esperando a resposta dele.
        final shown = resultsOf(notifier);
        expect(
          (shown.query, shown.state is PagedLoading<Movie>),
          (SearchQuery('matriz'), true),
        );
      });
    });

    test('deve descartar a lista do termo anterior', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);
        final previous = resultsOf(notifier);
        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);

        expect(() => previous.addListener(() {}), throwsFlutterError);
      });
    });
  });

  group('espera do 429', () {
    const wait = Duration(seconds: 10);

    /// Abre "matrix" e responde com 429 pedindo [retryAfter].
    void rateLimited(
      SearchNotifier notifier,
      FakeAsync async, {
      Duration? retryAfter = wait,
    }) {
      notifier.onQueryChanged('matrix');
      async.elapse(SearchNotifier.debounce);
      repository.fail(RateLimitFailure(retryAfter: retryAfter));
      async.flushMicrotasks();
    }

    test('não deve pedir um termo novo durante a espera', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async);

        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('deve manter o erro do termo anterior na tela durante a espera', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async);

        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);

        expect(resultsOf(notifier).query, SearchQuery('matrix'));
      });
    });

    test('deve pedir o último termo digitado quando a espera acaba', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async);
        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);
        notifier.onQueryChanged('matrizes');
        async.elapse(SearchNotifier.debounce);

        async.elapse(wait);

        expect(repository.requestedQueries, [
          SearchQuery('matrix'),
          SearchQuery('matrizes'),
        ]);
      });
    });

    test('apagar e redigitar deve dizer que a busca está esperando', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async);
        notifier
          ..onQueryChanged('m')
          ..onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        expect(notifier.state, isA<SearchWaiting>());
      });
    });

    test('deve segurar também a busca pelo teclado', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async);

        notifier.submit('matriz');

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('deve limitar a espera a 60 s', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async, retryAfter: const Duration(hours: 1));
        notifier.onQueryChanged('matriz');

        async.elapse(const Duration(seconds: 60));

        expect(repository.requestedQueries.last, SearchQuery('matriz'));
      });
    });

    test('deve valer para o 429 da próxima página', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);
        repository.complete(moviePage(page: 1));
        async.flushMicrotasks();
        unawaited(resultsOf(notifier).loadMore());
        repository.fail(const RateLimitFailure(retryAfter: wait));
        async.flushMicrotasks();

        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, [
          SearchQuery('matrix'),
          SearchQuery('matrix'),
        ]);
      });
    });

    test('sem retryAfter deve pedir o termo novo sem esperar', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async, retryAfter: null);

        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries.last, SearchQuery('matriz'));
      });
    });

    test('voltar ao termo mostrado deve descartar o termo que esperava', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async);
        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        async.elapse(wait);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('apagar até o termo curto deve descartar o termo que esperava', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async);
        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);
        notifier.onQueryChanged('m');

        async.elapse(wait);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('limpar deve descartar o termo que esperava', () {
      withNotifier((notifier, async) {
        rateLimited(notifier, async);
        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);

        notifier.clear();
        async.elapse(wait);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('dispose deve cancelar a espera', () {
      fakeAsync((async) {
        final notifier = SearchNotifier(
          movieRepository: repository,
          seriesRepository: seriesRepository,
          personRepository: personRepository,
        );
        rateLimited(notifier, async);
        notifier.onQueryChanged('matriz');
        async.elapse(SearchNotifier.debounce);

        notifier.dispose();
        async.elapse(wait);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });
  });

  group('buscar pelo teclado', () {
    test('deve pedir na hora, sem esperar', () {
      withNotifier((notifier, _) {
        notifier.submit('matrix');

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('deve cancelar a espera do mesmo termo', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        notifier.submit('matrix');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, [SearchQuery('matrix')]);
      });
    });

    test('não deve pedir um termo curto', () {
      withNotifier((notifier, _) {
        notifier.submit('a');

        expect(repository.requestedQueries, isEmpty);
      });
    });
  });

  group('limpar', () {
    test('deve voltar ao estado inicial', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        notifier.clear();

        expect(notifier.state, isA<SearchIdle>());
      });
    });

    test('deve cancelar a espera pendente', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        notifier.clear();
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, isEmpty);
      });
    });

    test('deve descartar a lista da busca', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);
        final results = resultsOf(notifier);

        notifier.clear();

        expect(() => results.addListener(() {}), throwsFlutterError);
      });
    });

    test('deve buscar de novo o mesmo termo depois de limpar', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);
        notifier.clear();
        notifier.onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, [
          SearchQuery('matrix'),
          SearchQuery('matrix'),
        ]);
      });
    });

    test('não deve notificar quando já está no inicial', () {
      withNotifier((notifier, _) {
        var notified = 0;
        notifier.addListener(() => notified++);

        notifier.clear();

        expect(notified, 0);
      });
    });
  });

  group('filmes ou séries', () {
    const wait = Duration(seconds: 10);

    test('deve começar em filmes', () {
      withNotifier((notifier, _) {
        expect(notifier.kind, MediaKind.movies);
      });
    });

    test('deve buscar na hora nas séries o termo do campo', () {
      withNotifier((notifier, async) {
        notifier.onQueryChanged('dark');
        async.elapse(SearchNotifier.debounce);

        notifier.select(MediaKind.series);

        expect(seriesRepository.requestedQueries, [SearchQuery('dark')]);
      });
    });

    test('deve abrir a lista de séries', () {
      withNotifier((notifier, _) {
        notifier
          ..submit('dark')
          ..select(MediaKind.series);

        expect(notifier.state, isA<SeriesSearchActive>());
      });
    });

    test('deve buscar nos filmes ao voltar', () {
      withNotifier((notifier, _) {
        notifier
          ..submit('dark')
          ..select(MediaKind.series)
          ..select(MediaKind.movies);

        expect(repository.requestedQueries, [
          SearchQuery('dark'),
          SearchQuery('dark'),
        ]);
      });
    });

    test('deve buscar nas séries o termo digitado depois da troca', () {
      withNotifier((notifier, async) {
        notifier
          ..select(MediaKind.series)
          ..onQueryChanged('dark');
        async.elapse(SearchNotifier.debounce);

        expect(
          (
            seriesRepository.requestedQueries.length,
            repository.requestedQueries.length,
          ),
          (1, 0),
        );
      });
    });

    test('tocar no lado já escolhido não deve pedir de novo', () {
      withNotifier((notifier, _) {
        notifier
          ..submit('dark')
          ..select(MediaKind.movies);

        expect(repository.requestedQueries, [SearchQuery('dark')]);
      });
    });

    test('sem termo não deve pedir nada', () {
      withNotifier((notifier, async) {
        notifier.select(MediaKind.series);
        async.elapse(SearchNotifier.debounce);

        expect(seriesRepository.requestedQueries, isEmpty);
      });
    });

    test('sem termo deve notificar a troca', () {
      withNotifier((notifier, _) {
        var notified = 0;
        notifier
          ..addListener(() => notified++)
          ..select(MediaKind.series);

        expect((notifier.kind, notified), (MediaKind.series, 1));
      });
    });

    test('depois de limpar não deve buscar o termo apagado', () {
      withNotifier((notifier, _) {
        notifier
          ..submit('dark')
          ..clear()
          ..select(MediaKind.series);

        expect(seriesRepository.requestedQueries, isEmpty);
      });
    });

    test('limpar deve manter o lado escolhido', () {
      withNotifier((notifier, _) {
        notifier
          ..select(MediaKind.series)
          ..clear();

        expect(notifier.kind, MediaKind.series);
      });
    });

    test('durante o debounce deve fazer um pedido só, nas séries', () {
      withNotifier((notifier, async) {
        notifier
          ..onQueryChanged('dark')
          ..select(MediaKind.series);
        async.elapse(SearchNotifier.debounce);

        expect(
          (
            seriesRepository.requestedQueries.length,
            repository.requestedQueries.length,
          ),
          (1, 0),
        );
      });
    });

    test('deve descartar a resposta atrasada do lado anterior', () {
      withNotifier((notifier, async) {
        notifier
          ..submit('dark')
          ..select(MediaKind.series);

        repository.complete(moviePage(page: 1));
        async.flushMicrotasks();

        expect(resultsOf(notifier).state, isA<PagedLoading<Object>>());
      });
    });

    test('deve descartar a lista do lado anterior', () {
      withNotifier((notifier, _) {
        notifier.submit('dark');
        final previous = resultsOf(notifier);

        notifier.select(MediaKind.series);

        expect(() => previous.addListener(() {}), throwsFlutterError);
      });
    });

    group('na espera do 429', () {
      void rateLimited(SearchNotifier notifier, FakeAsync async) {
        notifier.submit('dark');
        repository.fail(const RateLimitFailure(retryAfter: wait));
        async.flushMicrotasks();
      }

      test('não deve pedir as séries', () {
        withNotifier((notifier, async) {
          rateLimited(notifier, async);

          notifier.select(MediaKind.series);

          expect(seriesRepository.requestedQueries, isEmpty);
        });
      });

      test('deve sair da lista de filmes e dizer que está esperando', () {
        withNotifier((notifier, async) {
          rateLimited(notifier, async);

          notifier.select(MediaKind.series);

          expect(notifier.state, isA<SearchWaiting>());
        });
      });

      test('deve pedir as séries quando a espera acaba', () {
        withNotifier((notifier, async) {
          rateLimited(notifier, async);
          notifier.select(MediaKind.series);

          async.elapse(wait);

          expect(seriesRepository.requestedQueries, [SearchQuery('dark')]);
        });
      });

      test('voltar aos filmes deve pedir uma vez só, no fim da espera', () {
        withNotifier((notifier, async) {
          rateLimited(notifier, async);
          notifier
            ..select(MediaKind.series)
            ..select(MediaKind.movies);

          async.elapse(wait);

          expect(
            (
              repository.requestedQueries.length,
              seriesRepository.requestedQueries.length,
            ),
            (2, 0),
          );
        });
      });

      test('o 429 das séries deve segurar também os filmes', () {
        withNotifier((notifier, async) {
          notifier
            ..select(MediaKind.series)
            ..submit('dark');
          seriesRepository.fail(const RateLimitFailure(retryAfter: wait));
          async.flushMicrotasks();

          notifier.select(MediaKind.movies);

          expect(repository.requestedQueries, isEmpty);
        });
      });
    });
  });

  group('dispose', () {
    test('deve cancelar a espera pendente', () {
      fakeAsync((async) {
        SearchNotifier(
            movieRepository: repository,
            seriesRepository: seriesRepository,
            personRepository: personRepository,
          )
          ..onQueryChanged('matrix')
          ..dispose();
        async.elapse(SearchNotifier.debounce);

        expect(repository.requestedQueries, isEmpty);
      });
    });

    test('deve descartar a lista da busca', () {
      fakeAsync((async) {
        final notifier = SearchNotifier(
          movieRepository: repository,
          seriesRepository: seriesRepository,
          personRepository: personRepository,
        )..onQueryChanged('matrix');
        async.elapse(SearchNotifier.debounce);
        final results = resultsOf(notifier);

        notifier.dispose();

        expect(() => results.addListener(() {}), throwsFlutterError);
      });
    });
  });

  group('pessoas', () {
    const tom = PersonSummary(id: 31, name: 'Tom Hanks');

    setUp(() => personRepository.holdSearches = true);

    void open(SearchNotifier notifier, FakeAsync async, String text) {
      notifier.onQueryChanged(text);
      async.elapse(SearchNotifier.debounce);
    }

    void answerTitles(FakeAsync async, {int count = 1}) {
      repository.complete(moviePage(page: 1, count: count, totalPages: 1));
      async.flushMicrotasks();
    }

    void answerPeople(FakeAsync async) {
      personRepository.completeSearch(const [tom]);
      async.flushMicrotasks();
    }

    test('deve buscar as pessoas com o mesmo termo', () {
      withNotifier((notifier, async) {
        open(notifier, async, 'tom');
        answerTitles(async);
        answerPeople(async);

        expect(
          [personRepository.requestedQueries, resultsOf(notifier).people],
          [
            [SearchQuery('tom')],
            [tom],
          ],
        );
      });
    });

    test('os títulos devem esperar as pessoas, para a grade não saltar', () {
      withNotifier((notifier, async) {
        open(notifier, async, 'tom');
        answerTitles(async);

        expect(resultsOf(notifier).state, isA<PagedLoading<Object>>());
      });
    });

    test('a espera pelas pessoas deve ter um teto', () {
      withNotifier((notifier, async) {
        open(notifier, async, 'tom');
        answerTitles(async);
        async.elapse(SearchResultsNotifier.peopleWait);

        expect(
          [resultsOf(notifier).state, resultsOf(notifier).people],
          [isA<PagedLoaded<Object>>(), isEmpty],
        );
      });
    });

    test('a falha das pessoas não deve derrubar os títulos', () {
      withNotifier((notifier, async) {
        open(notifier, async, 'tom');
        personRepository.failSearch(const NetworkFailure());
        answerTitles(async);

        expect(resultsOf(notifier).state, isA<PagedLoaded<Object>>());
      });
    });

    test('sem títulos e com as pessoas falhando, deve ser erro, e não vazio, '
        'e tentar de novo deve refazer os dois', () {
      withNotifier((notifier, async) {
        open(notifier, async, 'tom');
        personRepository.failSearch(const NetworkFailure());
        answerTitles(async, count: 0);
        final failed = resultsOf(notifier).state;

        unawaited(resultsOf(notifier).load());
        answerTitles(async, count: 0);
        answerPeople(async);

        expect(
          [failed, resultsOf(notifier).state, resultsOf(notifier).people],
          [
            isA<PagedError<Object>>(),
            isA<PagedEmpty<Object>>(),
            [tom],
          ],
        );
      });
    });

    test('o 429 das pessoas também deve segurar o termo seguinte', () {
      withNotifier((notifier, async) {
        open(notifier, async, 'tom');
        personRepository.failSearch(
          const RateLimitFailure(retryAfter: Duration(seconds: 20)),
        );
        answerTitles(async);

        open(notifier, async, 'ana');
        final during = personRepository.requestedQueries.length;
        async.elapse(const Duration(seconds: 20));

        expect((during, personRepository.requestedQueries.length), (1, 2));
      });
    });

    test('trocar entre filmes e séries não deve pedir as pessoas de novo', () {
      withNotifier((notifier, async) {
        open(notifier, async, 'tom');
        answerTitles(async);
        answerPeople(async);

        notifier.select(MediaKind.series);
        async.flushMicrotasks();

        expect(personRepository.requestedQueries.length, 1);
      });
    });

    test('a resposta depois do dispose deve ser descartada', () {
      withNotifier((notifier, async) => open(notifier, async, 'tom'));

      expect(
        () => personRepository.completeSearch(const [tom]),
        returnsNormally,
      );
    });
  });
}
