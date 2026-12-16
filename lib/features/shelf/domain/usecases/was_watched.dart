import 'dart:async';

import '../entities/shelf_entry.dart';
import '../entities/shelf_mark.dart';
import '../repositories/shelf_repository.dart';

/// Se o título tem a marca Já vi. Na dúvida (sem conta, falha ou demora),
/// responde que não: quem pergunta é o sorteio, e repetir um título é melhor
/// do que não sugerir nada.
final class WasWatched {
  const WasWatched(this._shelf, {this.maxWait = const Duration(seconds: 2)});

  final ShelfRepository _shelf;
  final Duration maxWait;

  Future<bool> call(int titleId) async {
    final answer = Completer<bool>();
    void reply({required bool watched}) {
      if (!answer.isCompleted) answer.complete(watched);
    }

    final subscription = _shelf
        .watchTitle(titleId)
        .listen(
          (entry) => reply(
            watched: switch (entry) {
              OnShelf(:final title) => title.isMarked(ShelfMark.watched),
              NotOnShelf() => false,
            },
          ),
          onError: (_) => reply(watched: false),
          // O logout encerra o stream, talvez antes do primeiro valor.
          onDone: () => reply(watched: false),
        );
    final timer = Timer(maxWait, () => reply(watched: false));
    final watched = await answer.future;
    timer.cancel();
    // Sem esperar o cancelamento: a resposta já está aqui.
    unawaited(subscription.cancel());
    return watched;
  }
}
