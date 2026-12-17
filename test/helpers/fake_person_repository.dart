import 'dart:async';

import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person_summary.dart';
import 'package:ja_vi_esse_filme/features/people/domain/repositories/person_repository.dart';

/// Cada pessoa pedida fica pendente até o [complete] ou o [fail]. As
/// buscas não acham ninguém, a não ser com [holdSearches]: aí ficam pendentes
/// até o [completeSearch] ou o [failSearch].
class FakePersonRepository implements PersonRepository {
  final requestedIds = <int>[];
  Completer<Person>? _pending;

  @override
  Future<Person> person(int id) {
    requestedIds.add(id);
    return (_pending = Completer<Person>()).future;
  }

  void complete(Person person) => _pending!.complete(person);

  void fail(Object error) => _pending!.completeError(error);

  bool holdSearches = false;
  final requestedQueries = <SearchQuery>[];
  final _searches = <Completer<List<PersonSummary>>>[];

  @override
  Future<List<PersonSummary>> search(SearchQuery query) {
    requestedQueries.add(query);
    if (!holdSearches) return Future.value(const []);
    final completer = Completer<List<PersonSummary>>();
    _searches.add(completer);
    return completer.future;
  }

  void completeSearch(List<PersonSummary> people) =>
      _searches.removeAt(0).complete(people);

  void failSearch(Object error) => _searches.removeAt(0).completeError(error);

  /// A resposta do [trending]: uma lista ou um erro, na hora.
  Object trendingAnswer = const <PersonSummary>[];
  int trendingCalls = 0;

  @override
  Future<List<PersonSummary>> trending() async {
    trendingCalls++;
    return switch (trendingAnswer) {
      final List<PersonSummary> people => people,
      final answer => throw answer,
    };
  }
}
