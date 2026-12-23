import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/explore/discover_query.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';

void main() {
  test('deve pedir por popularidade e sem conteúdo adulto', () {
    expect(
      discoverQuery(
        const TitleFilter(),
        kind: MediaKind.movies,
        genreId: 35,
        page: 2,
      ),
      {
        'with_genres': '35',
        'sort_by': 'popularity.desc',
        'page': '2',
        'include_adult': 'false',
      },
    );
  });

  test('sem gênero, não deve mandar o with_genres', () {
    expect(
      discoverQuery(
        const TitleFilter(),
        kind: MediaKind.movies,
        genreId: null,
        page: 1,
      ),
      isNot(contains('with_genres')),
    );
  });

  test('cada país deve pedir o código ISO dele', () {
    expect(
      {
        for (final country in OriginCountry.values)
          country: discoverQuery(
            TitleFilter(country: country),
            kind: MediaKind.movies,
            genreId: null,
            page: 1,
          )['with_origin_country'],
      },
      {
        OriginCountry.brazil: 'BR',
        OriginCountry.germany: 'DE',
        OriginCountry.argentina: 'AR',
        OriginCountry.southKorea: 'KR',
        OriginCountry.spain: 'ES',
        OriginCountry.unitedStates: 'US',
        OriginCountry.france: 'FR',
        OriginCountry.india: 'IN',
        OriginCountry.italy: 'IT',
        OriginCountry.japan: 'JP',
        OriginCountry.mexico: 'MX',
        OriginCountry.portugal: 'PT',
        OriginCountry.unitedKingdom: 'GB',
        OriginCountry.turkey: 'TR',
      },
    );
  });

  test('a nota deve pedir também um mínimo de votos', () {
    expect(
      {
        for (final rating in MinimumRating.values)
          rating: switch (discoverQuery(
            TitleFilter(rating: rating),
            kind: MediaKind.movies,
            genreId: null,
            page: 1,
          )) {
            final query => (query['vote_average.gte'], query['vote_count.gte']),
          },
      },
      {
        MinimumRating.six: ('6', '50'),
        MinimumRating.seven: ('7', '50'),
        MinimumRating.eight: ('8', '50'),
      },
    );
  });

  test('só conhecidos, sem nota, deve pedir o mínimo de votos', () {
    final query = discoverQuery(
      const TitleFilter(knownOnly: true),
      kind: MediaKind.movies,
      genreId: null,
      page: 1,
    );

    expect((query['vote_average.gte'], query['vote_count.gte']), (null, '50'));
  });

  test('os serviços devem pedir só assinatura ou grátis no Brasil', () {
    final query = discoverQuery(
      const TitleFilter(streamings: {119, 8}),
      kind: MediaKind.movies,
      genreId: null,
      page: 1,
    );

    expect(
      (
        query['with_watch_providers'],
        query['watch_region'],
        query['with_watch_monetization_types'],
      ),
      ('8|119', 'BR', 'flatrate|free|ads'),
    );
  });

  test('a duração deve pedir os minutos, sem curtas nem duração zerada', () {
    expect(
      {
        for (final runtime in MovieRuntime.values)
          runtime: switch (discoverQuery(
            TitleFilter(runtime: runtime),
            kind: MediaKind.movies,
            genreId: null,
            page: 1,
          )) {
            final query => (
              query['with_runtime.gte'],
              query['with_runtime.lte'],
            ),
          },
      },
      {
        MovieRuntime.upTo90: ('40', '90'),
        MovieRuntime.upTo120: ('40', '120'),
        MovieRuntime.over120: ('121', null),
      },
    );
  });

  test('a década deve ir na data de cada tipo', () {
    Map<String, String> datesOf(MediaKind kind, Decade decade) => {
      for (final MapEntry(:key, :value) in discoverQuery(
        TitleFilter(decade: decade),
        kind: kind,
        genreId: null,
        page: 1,
      ).entries)
        if (key.contains('date')) key: value,
    };

    expect(
      [
        datesOf(MediaKind.movies, Decade.nineties),
        datesOf(MediaKind.series, Decade.twentyTens),
        datesOf(MediaKind.movies, Decade.older),
      ],
      [
        {
          'primary_release_date.gte': '1990-01-01',
          'primary_release_date.lte': '1999-12-31',
        },
        {
          'first_air_date.gte': '2010-01-01',
          'first_air_date.lte': '2019-12-31',
        },
        {'primary_release_date.lte': '1979-12-31'},
      ],
    );
  });

  test('a classificação deve ser a do Brasil, da escolhida para baixo', () {
    expect(
      [
        for (final age in MaximumAge.values)
          switch (discoverQuery(
            TitleFilter(maximumAge: age),
            kind: MediaKind.movies,
            genreId: null,
            page: 1,
          )) {
            final query => (
              query['certification_country'],
              query['certification.lte'],
            ),
          },
      ],
      [('BR', 'L'), ('BR', '10'), ('BR', '12'), ('BR', '14'), ('BR', '16')],
    );
  });

  test('tema, estúdio e emissora devem ir com o número do TMDB', () {
    final query = discoverQuery(
      const TitleFilter(
        theme: TitleTheme.christmas,
        studio: Studio.pixar,
        network: Network.hbo,
      ),
      kind: MediaKind.movies,
      genreId: null,
      page: 1,
    );

    expect(
      [query['with_keywords'], query['with_companies'], query['with_networks']],
      ['207317', '3', '49'],
    );
  });

  test('cada opção deve ter o número dela no TMDB', () {
    String? idOf(TitleFilter filter, String field) => discoverQuery(
      filter,
      kind: MediaKind.movies,
      genreId: null,
      page: 1,
    )[field];

    expect(
      [
        {
          for (final t in TitleTheme.values)
            t: idOf(TitleFilter(theme: t), 'with_keywords'),
        },
        {
          for (final s in Studio.values)
            s: idOf(TitleFilter(studio: s), 'with_companies'),
        },
        {
          for (final n in Network.values)
            n: idOf(TitleFilter(network: n), 'with_networks'),
        },
      ],
      const [
        {
          TitleTheme.anime: '210024',
          TitleTheme.book: '818',
          TitleTheme.biography: '5565',
          TitleTheme.wedding: '13027',
          TitleTheme.dinosaurs: '12616',
          TitleTheme.highSchool: '6270',
          TitleTheme.space: '9882',
          TitleTheme.sports: '6075',
          TitleTheme.trueStory: '9672',
          TitleTheme.dystopia: '4565',
          TitleTheme.magic: '2343',
          TitleTheme.musical: '4344',
          TitleTheme.christmas: '207317',
          TitleTheme.pirates: '12988',
          TitleTheme.robots: '14544',
          TitleTheme.heist: '10051',
          TitleTheme.serialKiller: '10714',
          TitleTheme.superheroes: '9715',
          TitleTheme.vampires: '3133',
          TitleTheme.timeTravel: '4379',
          TitleTheme.zombies: '12377',
        },
        {
          Studio.a24: '41077',
          Studio.disney: '2',
          Studio.dreamworks: '521',
          Studio.ghibli: '10342',
          Studio.illumination: '6704',
          Studio.marvel: '420',
          Studio.paramount: '4',
          Studio.pixar: '3',
          Studio.sony: '5',
          Studio.universal: '33',
          Studio.warner: '174',
        },
        {
          Network.abc: '2',
          Network.appleTv: '2552',
          Network.bbcOne: '4',
          Network.disneyPlus: '2739',
          Network.fox: '19',
          Network.globo: '3290',
          Network.hbo: '49',
          Network.nbc: '6',
          Network.netflix: '213',
          Network.primeVideo: '1024',
          Network.tvn: '866',
        },
      ],
    );
  });

  test('sem desenhos, deve tirar a animação dos filmes e das séries', () {
    expect(
      [
        for (final kind in MediaKind.values)
          discoverQuery(
            const TitleFilter(noAnimation: true),
            kind: kind,
            genreId: null,
            page: 1,
          )['without_genres'],
      ],
      ['16', '16'],
    );
  });

  test('com desenhos, não deve mandar o without_genres', () {
    expect(
      discoverQuery(
        const TitleFilter(),
        kind: MediaKind.movies,
        genreId: null,
        page: 1,
      ),
      isNot(contains('without_genres')),
    );
  });
}
