import 'package:flutter/foundation.dart';

import 'secret_redactor.dart';

/// Recebe todo erro não tratado do app. O `main.dart` junta o log local e o
/// serviço de relatórios com [reportToAll] (decisão 022).
typedef ErrorReporter = void Function(Object error, StackTrace? stack);

/// Captura erros do framework e erros assíncronos que escapariam da zona raiz.
void registerErrorHandlers({ErrorReporter report = logUnhandledError}) {
  FlutterError.onError = (details) {
    // Em release, o console padrão também imprime no logcat, sem passar pelo
    // report. O report fica como o único caminho do erro fora do debug.
    if (kDebugMode) FlutterError.presentError(details);
    report(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    report(error, stack);
    return true;
  };
}

// A mensagem passa pelo redator porque algumas exceções levam
// dados da requisição (a ClientException do http inclui a URI); rede e storage
// já convertem as suas em falhas tipadas, e o redator é a segunda barreira.
void logUnhandledError(Object error, StackTrace? stack) {
  debugPrint(redactSecrets('Erro não tratado: $error'));
  if (stack != null) debugPrint(redactSecrets(stack.toString()));
}

/// O log no logcat só em debug: em release, o `debugPrint` também aparece no
/// logcat, e o erro sai do aparelho só pelo serviço de relatórios, com o
/// consentimento do usuário (decisão 022). [debugMode] existe para o teste.
ErrorReporter localErrorLog({bool debugMode = kDebugMode}) =>
    debugMode ? logUnhandledError : (error, stack) {};

/// Um reporter que repassa o erro a cada um de [reporters], em ordem.
ErrorReporter reportToAll(List<ErrorReporter> reporters) => (error, stack) {
  for (final report in reporters) {
    report(error, stack);
  }
};
