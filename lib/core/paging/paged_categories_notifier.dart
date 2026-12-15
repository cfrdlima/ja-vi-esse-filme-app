import 'dart:async';

import 'package:flutter/foundation.dart';

import 'paged_notifier.dart';

/// A categoria escolhida e uma lista paginada por categoria. As listas ficam
/// vivas: voltar a uma categoria mostra os itens e a página já carregados,
/// sem pedir de novo ao TMDB.
abstract class PagedCategoriesNotifier<C, L extends PagedNotifier<Object>>
    extends ChangeNotifier {
  /// Já começa carregando a [initial]: a tela nunca mostra uma lista que
  /// ninguém pediu.
  PagedCategoriesNotifier(C initial) : _category = initial {
    _open(initial);
  }

  final _lists = <C, L>{};

  C _category;
  C get category => _category;

  L get current => _lists[_category]!;

  /// Cria a lista da [category]. É chamado já no construtor, então só pode
  /// usar campos que a subclasse preenche na lista de inicialização.
  @protected
  L createList(C category);

  /// Mostra a [category] e carrega a lista dela na primeira vez.
  void select(C category) {
    if (category == _category) return;
    _category = category;
    _open(category);
    notifyListeners();
  }

  void _open(C category) {
    if (_lists.containsKey(category)) return;
    final list = createList(category);
    _lists[category] = list;
    // A lista guarda o resultado, inclusive a falha, no estado.
    unawaited(list.load());
  }

  @override
  void dispose() {
    for (final list in _lists.values) {
      list.dispose();
    }
    super.dispose();
  }
}
