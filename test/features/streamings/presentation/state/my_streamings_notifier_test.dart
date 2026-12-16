import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/my_streamings_notifier.dart';

import '../../../../helpers/fake_my_streamings_repository.dart';

void main() {
  late FakeMyStreamingsRepository repository;
  late MyStreamingsNotifier notifier;

  Future<void> start([Set<int> saved = const {}]) async {
    repository = FakeMyStreamingsRepository(saved);
    notifier = MyStreamingsNotifier(repository: repository);
    addTearDown(notifier.dispose);
    await notifier.load();
  }

  test('deve começar com a escolha guardada', () async {
    await start({8});

    expect(notifier.chosen, {8});
  });

  test('marcar deve acrescentar e guardar', () async {
    await start({8});

    await notifier.toggle(119);

    expect(
      [notifier.chosen, repository.saved],
      [
        {8, 119},
        {8, 119},
      ],
    );
  });

  test('desmarcar deve tirar e guardar', () async {
    await start({8, 119});

    await notifier.toggle(8);

    expect(
      [notifier.chosen, repository.saved],
      [
        {119},
        {119},
      ],
    );
  });

  test('a falha ao guardar deve desfazer a marca e avisar', () async {
    await start({8});
    repository.failSaves = true;

    final saved = await notifier.toggle(119);

    expect((saved, notifier.chosen.contains(119)), (false, false));
  });
}
