import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/people/domain/entities/person.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series.dart';

void main() {
  PersonCredit<Movie> movie(int id, {int votes = 0, bool appearance = false}) =>
      PersonCredit(
        title: Movie(id: id, title: 'Filme $id'),
        voteCount: votes,
        isAppearance: appearance,
      );

  PersonCredit<Series> series(int id, {bool appearance = false}) =>
      PersonCredit(
        title: Series(id: id, name: 'Série $id'),
        isAppearance: appearance,
      );

  Person person({
    List<PersonCredit<Movie>> movies = const [],
    List<PersonCredit<Series>> series = const [],
  }) => Person(
    id: 1,
    name: 'Sônia Braga',
    movieCredits: movies,
    seriesCredits: series,
  );

  List<int> movieIds(Person person) => [for (final m in person.movies) m.id];

  test('deve pôr os títulos com mais votos primeiro', () {
    final result = person(
      movies: [movie(1, votes: 5), movie(2, votes: 90), movie(3, votes: 40)],
    );

    expect(movieIds(result), [2, 3, 1]);
  });

  test('deve manter a ordem recebida no empate de votos', () {
    final result = person(movies: [for (var i = 0; i < 40; i++) movie(i)]);

    expect(movieIds(result), [for (var i = 0; i < 30; i++) i]);
  });

  test('deve mostrar uma vez só o título em que fez dois papéis', () {
    final result = person(movies: [movie(1), movie(2), movie(1)]);

    expect(movieIds(result), [1, 2]);
  });

  test('deve deixar de fora as participações de quem tem algum papel', () {
    final result = person(
      movies: [movie(1), movie(2, votes: 900, appearance: true)],
      series: [series(1, appearance: true)],
    );

    expect(
      [movieIds(result), result.series],
      [
        [1],
        isEmpty,
      ],
    );
  });

  test('deve mostrar as participações de quem não tem nenhum papel', () {
    final result = person(series: [series(1, appearance: true)]);

    expect([for (final s in result.series) s.id], [1]);
  });
}
