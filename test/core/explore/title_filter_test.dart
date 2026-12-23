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

  test('com serviços, o filtro não deve estar vazio', () {
    expect(const TitleFilter(streamings: {8}).isEmpty, isFalse);
  });

  test('os mesmos serviços em outra ordem são o mesmo filtro', () {
    expect(
      const TitleFilter(streamings: {8, 119}),
      const TitleFilter(streamings: {119, 8}),
    );
  });

  test('trocar os serviços deve manter o país e a nota', () {
    const filter = TitleFilter(
      country: OriginCountry.japan,
      rating: MinimumRating.six,
    );

    expect(
      filter.withStreamings(const {8}),
      const TitleFilter(
        country: OriginCountry.japan,
        rating: MinimumRating.six,
        streamings: {8},
      ),
    );
  });

  test('trocar a duração deve manter o resto', () {
    const filter = TitleFilter(rating: MinimumRating.six, streamings: {8});

    expect(
      filter.withRuntime(MovieRuntime.upTo90),
      const TitleFilter(
        rating: MinimumRating.six,
        streamings: {8},
        runtime: MovieRuntime.upTo90,
      ),
    );
  });

  test('com uma duração, o filtro não deve estar vazio', () {
    expect(const TitleFilter(runtime: MovieRuntime.over120).isEmpty, isFalse);
  });

  test('trocar a década e a classificação deve manter o resto', () {
    const filter = TitleFilter(rating: MinimumRating.six);

    expect(
      filter
          .withDecade(Decade.eighties)
          .withMaximumAge(MaximumAge.twelve)
          .withRuntime(MovieRuntime.upTo90),
      const TitleFilter(
        rating: MinimumRating.six,
        runtime: MovieRuntime.upTo90,
        decade: Decade.eighties,
        maximumAge: MaximumAge.twelve,
      ),
    );
  });

  test('só com a década ou a classificação, não deve estar vazio', () {
    expect(
      [
        const TitleFilter(decade: Decade.older).isEmpty,
        const TitleFilter(maximumAge: MaximumAge.everyone).isEmpty,
      ],
      [false, false],
    );
  });

  test('trocar tema, estúdio e emissora deve manter o resto', () {
    expect(
      const TitleFilter(decade: Decade.eighties)
          .withTheme(TitleTheme.christmas)
          .withStudio(Studio.disney)
          .withNetwork(Network.hbo),
      const TitleFilter(
        decade: Decade.eighties,
        theme: TitleTheme.christmas,
        studio: Studio.disney,
        network: Network.hbo,
      ),
    );
  });

  test('filtros que diferem só num dos novos devem ser diferentes', () {
    const filters = [
      TitleFilter(),
      TitleFilter(theme: TitleTheme.christmas),
      TitleFilter(theme: TitleTheme.zombies),
      TitleFilter(studio: Studio.pixar),
      TitleFilter(studio: Studio.disney),
      TitleFilter(network: Network.hbo),
      TitleFilter(network: Network.globo),
    ];

    expect(filters.toSet().length, filters.length);
  });

  test('sem desenhos, o filtro não deve estar vazio', () {
    expect(const TitleFilter(noAnimation: true).isEmpty, isFalse);
  });

  test('ligar o sem desenhos deve manter o país', () {
    const filter = TitleFilter(country: OriginCountry.japan);

    expect(
      filter.withNoAnimation(true),
      const TitleFilter(country: OriginCountry.japan, noAnimation: true),
    );
  });

  test('trocar o país deve manter o sem desenhos', () {
    const filter = TitleFilter(noAnimation: true);

    expect(
      filter.withCountry(OriginCountry.brazil),
      const TitleFilter(country: OriginCountry.brazil, noAnimation: true),
    );
  });

  test('na troca de tipo, devem ir só os streamings e o sem desenhos', () {
    const filter = TitleFilter(
      country: OriginCountry.japan,
      rating: MinimumRating.eight,
      theme: TitleTheme.christmas,
      streamings: {8},
      noAnimation: true,
    );

    expect(
      filter.sharedByKinds,
      const TitleFilter(streamings: {8}, noAnimation: true),
    );
  });

  test(
    'só fazem desenhos a DreamWorks, o Ghibli, a Illumination e a Pixar',
    () {
      expect(
        [...Studio.values.where((studio) => studio.onlyAnimation)],
        [Studio.dreamworks, Studio.ghibli, Studio.illumination, Studio.pixar],
      );
    },
  );

  test('ligar o sem desenhos deve limpar o tema Anime', () {
    const filter = TitleFilter(theme: TitleTheme.anime);

    expect(filter.withNoAnimation(true), const TitleFilter(noAnimation: true));
  });

  test('ligar o sem desenhos deve manter um tema que não é desenho', () {
    const filter = TitleFilter(theme: TitleTheme.christmas);

    expect(
      filter.withNoAnimation(true),
      const TitleFilter(theme: TitleTheme.christmas, noAnimation: true),
    );
  });

  test('ligar o sem desenhos deve limpar um estúdio de desenhos', () {
    const filter = TitleFilter(studio: Studio.pixar);

    expect(filter.withNoAnimation(true), const TitleFilter(noAnimation: true));
  });

  test('ligar o sem desenhos deve manter um estúdio que não é só desenho', () {
    const filter = TitleFilter(studio: Studio.disney);

    expect(
      filter.withNoAnimation(true),
      const TitleFilter(studio: Studio.disney, noAnimation: true),
    );
  });
}
