import '../../../../core/details/details_notifier.dart';
import '../../domain/entities/person.dart';
import '../../domain/repositories/person_repository.dart';

/// A página de uma pessoa do elenco.
class PersonNotifier extends DetailsNotifier<Person> {
  PersonNotifier({required this._repository, required int? personId})
    : super(personId);

  final PersonRepository _repository;

  @override
  Future<Person> fetch(int id) => _repository.person(id);
}
