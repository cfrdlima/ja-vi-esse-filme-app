import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/media/by_media_kind.dart';
import '../../../../core/media/media_kind.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/title_copy.dart';
import '../../domain/repositories/shelf_repository.dart';
import '../../domain/usecases/choose_watched_on.dart';
import '../state/shelf_marks_notifier.dart';
import '../state/watched_diary_notifier.dart';
import '../state/watched_diary_state.dart';
import 'add_to_list.dart';
import 'shelf_marks_bar.dart';
import 'unwatch_dialog.dart';
import 'watched_diary_panel.dart';

/// As marcas de um filme ou de uma série, com a nota, o dia e o comentário no que já
/// foi assistido (decisões 018 e 029), gravadas na Estante do [kind]. Só o filme tem o
/// "Adicionar à lista" (decisões 019 e 026). Lê do contexto o
/// `ByMediaKind<ShelfRepository>`, o [AuthRepository] e, no filme, o
/// `MovieListsRepository`, montados no `main.dart`.
///
/// Sem cópia válida (título vazio ou id fora das regras, decisão 013), não
/// mostra nada: a Estante recusaria a marca.
class ShelfMarksSection extends StatelessWidget {
  const ShelfMarksSection({
    required this.kind,
    required this.titleId,
    required this.title,
    this.posterPath,
    super.key,
  });

  final MediaKind kind;
  final int titleId;
  final String title;
  final String? posterPath;

  @override
  Widget build(BuildContext context) {
    if (!TitleCopy.canCopy(titleId: titleId, title: title)) {
      return const SizedBox.shrink();
    }
    final copy = TitleCopy(
      titleId: titleId,
      title: title,
      posterPath: posterPath,
    );
    // O de dentro ouve o de fora, e o Flutter desmonta de dentro para fora:
    // o diário para de ouvir antes de as marcas fecharem.
    return ChangeNotifierProvider(
      create: (context) => ShelfMarksNotifier(
        shelf: context.read<ByMediaKind<ShelfRepository>>().of(kind),
        account: context.read<AuthRepository>().authStateChanges,
        copy: copy,
      ),
      child: ChangeNotifierProvider(
        create: (context) {
          final shelf = context.read<ByMediaKind<ShelfRepository>>().of(kind);
          return WatchedDiaryNotifier(
            shelf: shelf,
            chooseWatchedOn: ChooseWatchedOn(shelf: shelf, now: DateTime.now),
            watchedMovie: context.read<ShelfMarksNotifier>().watchedMovie,
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShelfMarksBar(confirmUnwatch: _confirmUnwatch),
            const WatchedDiaryPanel(),
            if (kind == MediaKind.movies) AddToListButton(copy: copy),
          ],
        ),
      ),
    );
  }

  /// Só pergunta quando há nota, dia ou comentário para apagar.
  static Future<bool> _confirmUnwatch(BuildContext context) async =>
      switch (context.read<WatchedDiaryNotifier>().state) {
        DiaryReady(hasPersonalData: true) => UnwatchDialog.confirm(context),
        _ => true,
      };
}
