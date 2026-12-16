import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/watch_options.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/streamings/domain/repositories/streaming_services_repository.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/streaming_services_notifier.dart';
import 'package:ja_vi_esse_filme/features/streamings/presentation/state/streaming_services_state.dart';

import '../../../../helpers/fake_streaming_services_repository.dart';

class _BrokenRepository implements StreamingServicesRepository {
  @override
  Future<List<WatchProvider>> available() async => throw Exception('bug');
}

void main() {
  test('carregar duas vezes deve fazer um pedido só', () {
    final repository = FakeStreamingServicesRepository();
    final notifier = StreamingServicesNotifier(repository: repository);
    addTearDown(notifier.dispose);

    unawaited(notifier.load());
    unawaited(notifier.load());

    expect(repository.requests, 1);
  });

  test('uma exceção sem tipo deve virar erro', () async {
    final notifier = StreamingServicesNotifier(repository: _BrokenRepository());
    addTearDown(notifier.dispose);

    await notifier.load();

    expect(
      notifier.state,
      isA<StreamingServicesError>().having(
        (state) => state.failure,
        'failure',
        isA<UnexpectedFailure>(),
      ),
    );
  });

  test('a resposta depois de fechar a tela deve ser descartada', () async {
    final repository = FakeStreamingServicesRepository();
    final notifier = StreamingServicesNotifier(repository: repository);
    final loading = notifier.load();
    notifier.dispose();

    repository.complete(const []);

    await expectLater(loading, completes);
  });
}
