import '../entities/person.dart';

/// Pessoas do elenco. As falhas são as de `core/error/failures.dart`.
abstract interface class PersonRepository {
  /// A pessoa [id], que é positivo. Pessoa que o TMDB não tem é
  /// `NotFoundFailure`.
  Future<Person> person(int id);
}
