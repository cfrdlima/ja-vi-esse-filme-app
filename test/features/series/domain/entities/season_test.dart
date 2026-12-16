import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/season.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';

void main() {
  List<int> shownNumbers(List<SeasonSummary> seasons) => [
    for (final season in SeriesDetails(
      id: 1,
      title: 'Série',
      overview: '',
      seasons: seasons,
    ).seasons)
      season.number,
  ];

  SeasonSummary season(int number, {int episodes = 10}) =>
      SeasonSummary(number: number, name: '', episodeCount: episodes);

  test('deve pôr as temporadas em ordem, com os especiais no fim', () {
    expect(shownNumbers([season(0), season(2), season(1)]), [1, 2, 0]);
  });

  test('deve deixar de fora a temporada sem episódios', () {
    expect(shownNumbers([season(1), season(2, episodes: 0)]), [1]);
  });
}
