import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';

import '../../domain/repositories/crash_reporting_repository.dart';
import 'crash_reporting_consent_state.dart';

/// O switch "Enviar relatórios de erro" do Perfil (decisão 022).
class CrashReportingConsentNotifier extends ChangeNotifier {
  CrashReportingConsentNotifier({required CrashReportingRepository repository})
    : _repository = repository,
      _state = ConsentReady(enabled: repository.isEnabled);

  final CrashReportingRepository _repository;
  CrashReportingConsentState _state;

  CrashReportingConsentState get state => _state;

  Future<void> enable() => _save(requested: true, save: _repository.enable);

  Future<void> disable() => _save(requested: false, save: _repository.disable);

  Future<void> retry() async {
    final state = _state;
    if (state is! ConsentSaveFailed) return;
    await (state.requested ? enable() : disable());
  }

  Future<void> _save({
    required bool requested,
    required Future<void> Function() save,
  }) async {
    _emit(ConsentSaving(enabled: requested));
    try {
      await save();
      _emit(ConsentReady(enabled: _repository.isEnabled));
    } on Failure {
      _emit(
        ConsentSaveFailed(enabled: _repository.isEnabled, requested: requested),
      );
    }
  }

  void _emit(CrashReportingConsentState state) {
    _state = state;
    notifyListeners();
  }
}
