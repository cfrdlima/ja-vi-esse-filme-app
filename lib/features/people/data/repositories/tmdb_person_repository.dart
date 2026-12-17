import '../../../../core/search/search_query.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/person_summary.dart';
import '../../domain/repositories/person_repository.dart';
import '../datasources/person_remote_data_source.dart';

class TmdbPersonRepository implements PersonRepository {
  TmdbPersonRepository({required this._remote});

  final PersonRemoteDataSource _remote;

  @override
  Future<Person> person(int id) {
    // Todo id do TMDB é positivo; pedir outro é bug do app.
    if (id < 1) throw RangeError.range(id, 1, null, 'id');
    return _remote.person(id);
  }

  @override
  Future<List<PersonSummary>> search(SearchQuery query) =>
      _remote.search(query);

  @override
  Future<List<PersonSummary>> trending() => _remote.trending();
}
