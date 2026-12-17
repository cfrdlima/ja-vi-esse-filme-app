import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/retry_wait.dart';
import '../../domain/entities/person_summary.dart';
import '../../domain/repositories/person_repository.dart';

/// Os atores em alta na semana. É um extra da Buscar: a falha não aparece, e a
/// próxima visita à tela tenta de novo.
class TrendingPeopleNotifier extends ChangeNotifier {
  TrendingPeopleNotifier({required this._repository});

  final PersonRepository _repository;

  List<PersonSummary> _people = const [];
  List<PersonSummary> get people => _people;

  bool _loading = false;
  bool _loaded = false;
  Timer? _rateLimitTimer;
  bool _disposed = false;

  Future<void> loadIfNeeded() async {
    if (_loading || _loaded || (_rateLimitTimer?.isActive ?? false)) return;
    _loading = true;
    try {
      _people = await _repository.trending();
      _loaded = true;
      if (!_disposed) notifyListeners();
    } on RateLimitFailure catch (failure) {
      _waitRateLimit(failure);
    } on Exception {
      // Os gêneros e o campo continuam na tela: não há o que avisar.
    } finally {
      _loading = false;
    }
  }

  // Insistir durante a espera prolongaria o limite, que é o mesmo da busca.
  void _waitRateLimit(RateLimitFailure failure) {
    if (_disposed) return;
    final asked = failure.retryAfter ?? maxRetryWait;
    _rateLimitTimer = Timer(asked > maxRetryWait ? maxRetryWait : asked, () {});
  }

  @override
  void dispose() {
    _rateLimitTimer?.cancel();
    _disposed = true;
    super.dispose();
  }
}
