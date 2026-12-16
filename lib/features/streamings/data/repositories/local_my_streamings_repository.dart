import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/my_streamings_repository.dart';

/// A escolha nas preferências do aparelho (decisão 028).
class LocalMyStreamingsRepository implements MyStreamingsRepository {
  const LocalMyStreamingsRepository();

  @visibleForTesting
  static const key = 'my_streamings';

  @override
  Future<Set<int>> load() async {
    final preferences = await SharedPreferences.getInstance();
    return {
      for (final id in preferences.getStringList(key) ?? const <String>[])
        ?int.tryParse(id),
    };
  }

  @override
  Future<void> save(Set<int> ids) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setStringList(key, [
      for (final id in ids) '$id',
    ]);
    if (!saved) throw const UnexpectedFailure('a escolha não foi gravada');
  }
}
