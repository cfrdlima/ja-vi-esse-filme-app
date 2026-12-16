import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/explore/discover_query.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';

void main() {
  test('deve pedir por popularidade e sem conteúdo adulto', () {
    expect(discoverQuery(const TitleFilter(), genreId: 35, page: 2), {
      'with_genres': '35',
      'sort_by': 'popularity.desc',
      'page': '2',
      'include_adult': 'false',
    });
  });

  test('sem gênero, não deve mandar o with_genres', () {
    expect(
      discoverQuery(const TitleFilter(), genreId: null, page: 1),
      isNot(contains('with_genres')),
    );
  });

  test('cada país deve pedir o código ISO dele', () {
    expect(
      {
        for (final country in OriginCountry.values)
          country: discoverQuery(
            TitleFilter(country: country),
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
}
