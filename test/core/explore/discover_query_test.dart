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

  test('cada opção deve ter um número só dela', () {
    Set<String?> idsOf<T>(List<T> options, TitleFilter Function(T) filterOf) =>
        {
          for (final option in options)
            switch (discoverQuery(
              filterOf(option),
              kind: MediaKind.movies,
              genreId: null,
              page: 1,
            )) {
              final query =>
                query['with_keywords'] ??
                    query['with_companies'] ??
                    query['with_networks'],
            },
        };

    expect(
      [
        idsOf(TitleTheme.values, (t) => TitleFilter(theme: t)).length,
        idsOf(Studio.values, (s) => TitleFilter(studio: s)).length,
        idsOf(Network.values, (n) => TitleFilter(network: n)).length,
      ],
      [TitleTheme.values.length, Studio.values.length, Network.values.length],
    );
  });
}
