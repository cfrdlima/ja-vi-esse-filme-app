import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_details.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/usecases/fits_runtime.dart';

import '../../../../helpers/fake_movie_repository.dart';

void main() {
  late FakeMovieRepository repository;

  setUp(() => repository = FakeMovieRepository());

  Future<bool> fits(MovieRuntime runtime, Duration? actual) {
    final answer = FitsRuntime(repository)(7, runtime);
    repository.completeDetails(
      MovieDetails(id: 7, title: 'Filme', overview: '', runtime: actual),
    );
    return answer;
  }

  test('deve comparar a duração de verdade com a escolhida', () async {
    expect(
      [
        await fits(MovieRuntime.upTo90, const Duration(minutes: 90)),
        await fits(MovieRuntime.upTo90, const Duration(minutes: 125)),
        await fits(MovieRuntime.over120, const Duration(minutes: 120)),
        await fits(MovieRuntime.over120, const Duration(minutes: 121)),
      ],
      [true, false, false, true],
    );
  });

  test('sem duração no TMDB, não deve servir', () async {
    expect(await fits(MovieRuntime.upTo120, null), isFalse);
  });

  test('sem duração escolhida, não deve pedir os detalhes', () async {
    expect(
      [await FitsRuntime(repository)(7, null), repository.requestedDetails],
      [true, isEmpty],
    );
  });
}
