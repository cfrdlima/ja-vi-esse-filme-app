import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';

void main() {
  test('sem nada escolhido, o filtro deve estar vazio', () {
    expect(const TitleFilter().isEmpty, isTrue);
  });

  test('com um país ou uma nota, o filtro não deve estar vazio', () {
    expect(
      [
        const TitleFilter(country: OriginCountry.brazil).isEmpty,
        const TitleFilter(rating: MinimumRating.seven).isEmpty,
      ],
      [false, false],
    );
  });

  test('trocar o país deve manter a nota', () {
    const filter = TitleFilter(
      country: OriginCountry.japan,
      rating: MinimumRating.eight,
    );

    expect(
      filter.withCountry(null),
      const TitleFilter(rating: MinimumRating.eight),
    );
  });

  test('trocar a nota deve manter o país', () {
    const filter = TitleFilter(country: OriginCountry.japan);

    expect(
      filter.withRating(MinimumRating.six),
      const TitleFilter(
        country: OriginCountry.japan,
        rating: MinimumRating.six,
      ),
    );
  });
}
