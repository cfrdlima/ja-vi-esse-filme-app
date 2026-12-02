import 'package:flutter/foundation.dart';

import '../../domain/repositories/crash_reporting_repository.dart';
import 'crash_reporting_consent_state.dart';

/// O switch "Enviar relatórios de erro" do Perfil (decisão 022).
class CrashReportingConsentNotifier extends ChangeNotifier {
  CrashReportingConsentNotifier({required CrashReportingRepository repository})
    : _repository = repository,
      _state = ConsentReady(enabled: repository.isEnabled);

  final CrashReportingRepository _repository;
  CrashReportingConsentState _state;
  bool _disposed = false;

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
    } on Object {
      // A escolha não foi gravada, e o SDK segue com a anterior, que volta
      // na próxima abertura. Ao desligar, o repositório já para o envio do
      // Dart nesta sessão, mas o switch mostra ligado, que é o que vale para
      // as falhas nativas e para as próximas aberturas (decisão 022).
      _emit(ConsentSaveFailed(enabled: !requested, requested: requested));
    }
  }

  void _emit(CrashReportingConsentState state) {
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
