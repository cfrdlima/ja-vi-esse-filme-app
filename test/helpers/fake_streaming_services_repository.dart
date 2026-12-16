import 'dart:async';

import 'package:ja_vi_esse_filme/core/details/watch_options.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/streamings/domain/repositories/streaming_services_repository.dart';

/// O teste decide quando e como cada pedido termina.
class FakeStreamingServicesRepository implements StreamingServicesRepository {
  final _pending = <Completer<List<WatchProvider>>>[];
  int requests = 0;

  @override
  Future<List<WatchProvider>> available() {
    requests++;
    final completer = Completer<List<WatchProvider>>();
    _pending.add(completer);
    return completer.future;
  }

  void complete(List<WatchProvider> services) =>
      _pending.removeAt(0).complete(services);

  void fail(Failure failure) => _pending.removeAt(0).completeError(failure);
}
