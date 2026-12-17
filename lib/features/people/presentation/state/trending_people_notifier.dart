import 'package:flutter/foundation.dart';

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
  bool _disposed = false;

  Future<void> loadIfNeeded() async {
    if (_loading || _people.isNotEmpty) return;
    _loading = true;
    try {
      _people = await _repository.trending();
      if (!_disposed) notifyListeners();
    } on Exception {
      // Os gêneros e o campo continuam na tela: não há o que avisar.
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
