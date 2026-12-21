import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/age_rating.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_details.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/usecases/fits_details.dart';

import '../../../../helpers/fake_movie_repository.dart';

void main() {
  late FakeMovieRepository repository;

  setUp(() => repository = FakeMovieRepository());

  Future<bool> fits(
    TitleFilter filter, {
    Duration? runtime,
    AgeRating? ageRating,
  }) {
    final answer = FitsDetails(repository)(7, filter);
    repository.completeDetails(
      MovieDetails(
        id: 7,
        title: 'Filme',
        overview: '',
        runtime: runtime,
        ageRating: ageRating,
      ),
    );
    return answer;
  }

  test('deve comparar a duração de verdade com a escolhida', () async {
    const upTo90 = TitleFilter(runtime: MovieRuntime.upTo90);
    const over120 = TitleFilter(runtime: MovieRuntime.over120);

    expect(
      [
        await fits(upTo90, runtime: const Duration(minutes: 90)),
        await fits(upTo90, runtime: const Duration(minutes: 125)),
        await fits(over120, runtime: const Duration(minutes: 120)),
        await fits(over120, runtime: const Duration(minutes: 121)),
      ],
      [true, false, false, true],
    );
  });

  test('sem duração no TMDB, não deve servir', () async {
    expect(
      await fits(const TitleFilter(runtime: MovieRuntime.upTo120)),
      isFalse,
    );
  });

  test('deve comparar a classificação de verdade com a escolhida', () async {
    const upTo12 = TitleFilter(maximumAge: MaximumAge.twelve);

    expect(
      [
        await fits(upTo12, ageRating: AgeRating.everyone),
        await fits(upTo12, ageRating: AgeRating.from12),
        await fits(upTo12, ageRating: AgeRating.from14),
      ],
      [true, true, false],
    );
  });

  test('sem classificação no Brasil, não deve servir', () async {
    expect(
      await fits(const TitleFilter(maximumAge: MaximumAge.sixteen)),
      isFalse,
    );
  });

  test('com as duas escolhas, deve pedir os detalhes uma vez só', () async {
    final answer = await fits(
      const TitleFilter(
        runtime: MovieRuntime.upTo120,
        maximumAge: MaximumAge.twelve,
      ),
      runtime: const Duration(minutes: 100),
      ageRating: AgeRating.from12,
    );

    expect(
      [answer, repository.requestedDetails],
      [
        true,
        [7],
      ],
    );
  });

  test('sem duração nem classificação, não deve pedir os detalhes', () async {
    expect(
      [
        await FitsDetails(repository)(
          7,
          const TitleFilter(rating: MinimumRating.seven),
        ),
        repository.requestedDetails,
      ],
      [true, isEmpty],
    );
  });
}
