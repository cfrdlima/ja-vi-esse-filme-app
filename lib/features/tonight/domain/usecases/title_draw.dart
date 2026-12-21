import 'dart:math';

import '../../../../core/paging/paged_result.dart';
import '../entities/suggestion.dart';

/// Um saco de títulos: cada [next] tira um que a pessoa ainda não viu, sem
/// repetir até o saco acabar. Aí ele enche de novo.
final class TitleDraw {
  TitleDraw({
    required this.fetchPage,
    required this.wasSeen,
    required this.fits,
    required this.random,
    required this.now,
    this.maxSkips = 20,
  });

  /// As páginas vêm da mais popular à menos: depois destas, os títulos são
  /// desconhecidos demais para uma sugestão.
  static const maxPages = 10;

  final Future<PagedResult<Suggestion>> Function(int page) fetchPage;
  final Future<bool> Function(int id) wasSeen;

  /// Confere no título o que a lista do TMDB não garante.
  final Future<bool> Function(int id) fits;
  final Random random;
  final DateTime Function() now;

  /// Quantos títulos pular antes de parar de procurar. Quem já viu quase tudo
  /// não pode ficar esperando: depois disso, vale um já visto. O que não serve
  /// para as escolhas nunca vale, e o sorteio termina sem título.
  final int maxSkips;

  int _lastPage = maxPages;
  late List<int> _pagesLeft = _allPages();
  List<Suggestion> _titles = [];
  bool _foundInThisBag = false;
  int? _lastId;
  bool _cancelled = false;

  List<int> _allPages() => [for (var p = 1; p <= _lastPage; p++) p];

  /// Ninguém mais espera o sorteio em andamento: ele termina sem título, em
  /// vez de seguir lendo a Estante.
  void cancel() => _cancelled = true;

  /// Nulo quando nada serve: não há título, a pessoa já viu todos, ou os
  /// tentados não cabem nas escolhas.
  Future<Suggestion?> next() async {
    var seen = 0;
    var unfit = 0;
    while (!_cancelled) {
      if (_titles.isEmpty) {
        if (_pagesLeft.isEmpty) {
          _pagesLeft = _allPages();
          if (!_foundInThisBag || _pagesLeft.isEmpty) return null;
          _foundInThisBag = false;
        }
        await _openPage();
        continue;
      }
      final title = _titles.removeLast();
      if (seen < maxSkips && await wasSeen(title.id) && ++seen < maxSkips) {
        continue;
      }
      if (!await fits(title.id)) {
        if (++unfit < maxSkips) continue;
        return null;
      }
      _foundInThisBag = true;
      _lastId = title.id;
      return title;
    }
    return null;
  }

  Future<void> _openPage() async {
    final page = _pagesLeft[random.nextInt(_pagesLeft.length)];
    final result = await fetchPage(page);
    // Só depois da resposta: uma página que falhou continua no saco.
    _pagesLeft.remove(page);
    // Quantas páginas existem só se sabe na primeira resposta.
    _lastPage = min(_lastPage, result.totalPages);
    _pagesLeft.removeWhere((left) => left > _lastPage);
    final today = now();
    _titles = [
      for (final title in result.items)
        if (title.isReleasedBy(today)) title,
    ]..shuffle(random);
    // O saco recomeçou com o título que acabou de sair: ele vai para o fundo,
    // senão "Sortear outro" pareceria não funcionar.
    if (_titles.length > 1 && _titles.last.id == _lastId) {
      _titles.insert(0, _titles.removeLast());
    }
  }
}
