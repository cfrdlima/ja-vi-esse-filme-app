import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/streaming_services_repository.dart';
import 'streaming_services_state.dart';

/// Os serviços do Brasil, carregados uma vez por tela.
class StreamingServicesNotifier extends ChangeNotifier {
  StreamingServicesNotifier({required this._repository});

  final StreamingServicesRepository _repository;

  StreamingServicesState _state = const StreamingServicesLoading();
  StreamingServicesState get state => _state;

  bool _loading = false;
  bool _disposed = false;

  /// Serve também para "tentar de novo".
  Future<void> load() async {
    if (_disposed || _loading) return;
    _loading = true;
    _emit(const StreamingServicesLoading());
    try {
      _emit(StreamingServicesLoaded(await _repository.available()));
    } on Failure catch (failure) {
      _emit(StreamingServicesError(failure));
    } on Exception {
      // Outra exceção não pode deixar a tela carregando para sempre.
      _emit(
        const StreamingServicesError(
          UnexpectedFailure('exceção fora das falhas tipadas'),
        ),
      );
    } finally {
      _loading = false;
    }
  }

  void _emit(StreamingServicesState state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
