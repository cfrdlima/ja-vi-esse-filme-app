import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/watch_options.dart';

void main() {
  const netflix = WatchProvider(id: 8, name: 'Netflix');
  const apple = WatchProvider(id: 2, name: 'Apple TV');
  const google = WatchProvider(id: 3, name: 'Google Play');

  List<int> ids(List<WatchProvider> providers) => [
    for (final provider in providers) provider.id,
  ];

  test('deve ficar vazio sem nenhum provedor', () {
    expect(WatchOptions().isEmpty, isTrue);
  });

  test('não deve ficar vazio com um provedor em qualquer grupo', () {
    final options = [
      WatchOptions(subscription: const [netflix]),
      WatchOptions(free: const [netflix]),
      WatchOptions(rentOrBuy: const [netflix]),
    ];

    expect(options.any((option) => option.isEmpty), isFalse);
  });

  test('deve mostrar uma vez só quem aluga e também vende', () {
    final options = WatchOptions(rentOrBuy: const [apple, google, apple]);

    expect(ids(options.rentOrBuy), [2, 3]);
  });

  test('deve manter em cada grupo o provedor que está em dois', () {
    final options = WatchOptions(
      subscription: const [apple],
      rentOrBuy: const [apple],
    );

    expect(
      [ids(options.subscription), ids(options.rentOrBuy)],
      [
        [2],
        [2],
      ],
    );
  });

  test('deve proteger os grupos contra mudança de fora', () {
    final options = WatchOptions(free: const [netflix]);

    expect(() => options.free.add(apple), throwsUnsupportedError);
  });
}
