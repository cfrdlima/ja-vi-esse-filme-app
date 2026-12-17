import '../../../../core/search/search_query.dart';
import '../entities/person.dart';
import '../entities/person_summary.dart';

/// Pessoas do elenco e da direção. As falhas são as de `core/error/failures.dart`.
abstract interface class PersonRepository {
  /// A pessoa [id], que é positivo. Pessoa que o TMDB não tem é
  /// `NotFoundFailure`.
  Future<Person> person(int id);

  /// As pessoas com o nome buscado, as mais conhecidas primeiro.
  Future<List<PersonSummary>> search(SearchQuery query);

  /// Os atores mais procurados da semana, até dez.
  Future<List<PersonSummary>> trending();
}
