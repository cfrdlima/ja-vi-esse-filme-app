import 'dart:async';

import 'package:ja_vi_esse_filme/features/people/domain/entities/person.dart';
import 'package:ja_vi_esse_filme/features/people/domain/repositories/person_repository.dart';

/// Cada pedido fica pendente até o [complete] ou o [fail].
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
}
