import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/tmdb_details_json.dart';
import 'package:ja_vi_esse_filme/core/details/watch_options.dart';

void main() {
  Map<String, Object?> provider(int id, {Object? name, Object? logo}) => {
    'provider_id': id,
    'provider_name': name ?? 'Serviço $id',
    'logo_path': logo,
    'display_priority': id,
  };

  WatchOptions parseBrazil(Object? brazil) => TmdbDetailsJson.watchOptions({
    'watch/providers': {
      'results': {'BR': brazil},
    },
  });

  List<int> ids(List<WatchProvider> providers) => [
    for (final provider in providers) provider.id,
  ];

  test('deve separar assinatura, de graça e aluguel ou compra', () {
    final options = parseBrazil({
      'flatrate': [provider(1)],
      'free': [provider(2)],
      'ads': [provider(3)],
      'rent': [provider(4)],
      'buy': [provider(5)],
    });

    expect(
      [ids(options.subscription), ids(options.free), ids(options.rentOrBuy)],
      [
        [1],
        [2, 3],
        [4, 5],
      ],
    );
  });

  test('deve converter o nome e o logo do serviço', () {
    final options = parseBrazil({
      'flatrate': [provider(8, name: 'Netflix', logo: '/netflix.jpg')],
    });

    final WatchProvider(:name, :logoPath) = options.subscription.single;
    expect((name, logoPath), ('Netflix', '/netflix.jpg'));
  });

  test('deve ignorar os serviços de outros países', () {
    final options = TmdbDetailsJson.watchOptions({
      'watch/providers': {
        'results': {
          'US': {
            'flatrate': [provider(1)],
          },
        },
      },
    });

    expect(options.isEmpty, isTrue);
  });

  test('deve descartar serviço sem nome, sem id ou que não é objeto', () {
    final options = parseBrazil({
      'flatrate': [
        provider(1, name: ''),
        {'provider_id': null, 'provider_name': 'Sem id'},
        'não é objeto',
        provider(2),
      ],
    });

    expect(ids(options.subscription), [2]);
  });

  test('deve ficar sem logo quando o caminho é inválido', () {
    final options = parseBrazil({
      'flatrate': [provider(1, logo: '//outro.host/x.jpg')],
    });

    expect(options.subscription.single.logoPath, isNull);
  });

  for (final (name, json) in <(String, Map<String, Object?>)>[
    ('sem o bloco', {}),
    ('com o bloco nulo', {'watch/providers': null}),
    (
      'com os resultados em lista',
      {
        'watch/providers': {'results': <Object?>[]},
      },
    ),
    (
      'com o Brasil nulo',
      {
        'watch/providers': {
          'results': {'BR': null},
        },
      },
    ),
    (
      'com os grupos nulos',
      {
        'watch/providers': {
          'results': {
            'BR': {'link': null, 'flatrate': null, 'rent': 'x'},
          },
        },
      },
    ),
  ]) {
    test('deve ficar vazio $name', () {
      expect(TmdbDetailsJson.watchOptions(json).isEmpty, isTrue);
    });
  }
}
