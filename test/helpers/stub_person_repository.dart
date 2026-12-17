import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person_summary.dart';
import 'package:ja_vi_esse_filme/features/people/domain/repositories/person_repository.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';

/// Responde na hora com a "Pessoa id", que atuou em [movies] e [series].
class StubPersonRepository implements PersonRepository {
  StubPersonRepository({
    this.movies = const [],
    this.series = const [],
    this.people = const [],
  });

  final List<Movie> movies;
  final List<Series> series;
  final List<PersonSummary> people;

  @override
  Future<Person> person(int id) async => Person(
    id: id,
    name: 'Pessoa $id',
    movieCredits: [for (final movie in movies) PersonCredit(title: movie)],
    seriesCredits: [for (final item in series) PersonCredit(title: item)],
  );

  @override
  Future<List<PersonSummary>> search(SearchQuery query) async => people;

  @override
  Future<List<PersonSummary>> trending() async => people;
}
