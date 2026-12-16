import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_saga.dart';

void main() {
  Movie movie(int id, [int? year]) => Movie(
    id: id,
    title: 'Filme $id',
    releaseDate: year == null ? null : DateTime(year),
  );

  List<int> idsOf(List<Movie> movies) => [
    for (final movie in MovieSaga(movies: movies).movies) movie.id,
  ];

  test('deve seguir a ordem de lançamento', () {
    expect(idsOf([movie(1, 2005), movie(2, 1999), movie(3, 2002)]), [2, 3, 1]);
  });

  test('deve deixar no fim, na ordem recebida, os filmes sem data', () {
    expect(idsOf([movie(1), movie(2), movie(3, 2002)]), [3, 1, 2]);
  });

  test('deve mostrar cada filme uma vez só', () {
    expect(idsOf([movie(1, 1999), movie(1, 1999)]), [1]);
  });
}
