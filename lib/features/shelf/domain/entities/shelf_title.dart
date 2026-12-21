import 'comment.dart';
import 'rating.dart';
import 'shelf_mark.dart';
import 'title_copy.dart';
import 'watched_on.dart';

/// Um filme ou uma série na Estante do usuário (decisões 013 e 026): a cópia
/// do TMDB e quando cada marca entrou, pela hora do servidor. O título
/// assistido também pode ter a nota, o dia em que foi assistido (decisão
/// 018) e um comentário (decisão 029). Só o filme pode estar em listas
/// personalizadas, com ou sem marca (decisões 019 e 026).
final class ShelfTitle {
  /// Recusa com [ArgumentError] um título sem marca e fora de qualquer lista
  /// (sem motivo, o documento é apagado, e o título sai da Estante) e a
  /// [rating], o [watchedOn] ou o [comment] sem a marca Assistido.
  ShelfTitle({
    required this.copy,
    required this.cachedAt,
    required Map<ShelfMark, DateTime> marks,
    this.rating,
    this.watchedOn,
    this.comment,
    Map<String, DateTime> lists = const {},
  }) : _marks = Map.unmodifiable(marks),
       _lists = Map.unmodifiable(lists) {
    if (marks.isEmpty && lists.isEmpty) {
      throw ArgumentError('precisa de uma marca ou de uma lista', 'marks');
    }
    if (_hasPersonalData && !isMarked(ShelfMark.watched)) {
      throw ArgumentError('nota, dia e comentário só no assistido');
    }
  }

  /// Os termos do TMDB (§1.C) limitam o cache a 6 meses. 180 dias ficam
  /// sempre abaixo disso, sem conta de calendário.
  static const copyMaxAge = Duration(days: 180);

  final TitleCopy copy;

  /// Quando a [copy] foi escrita, para contar o [copyMaxAge].
  final DateTime cachedAt;

  final Map<ShelfMark, DateTime> _marks;

  /// Id da lista para quando o filme entrou nela, pela hora do servidor.
  final Map<String, DateTime> _lists;

  /// Nula sem nota.
  final Rating? rating;

  /// Nulo quando o usuário não escolheu o dia.
  final WatchedOn? watchedOn;

  /// Nulo sem comentário.
  final Comment? comment;

  bool get _hasPersonalData =>
      rating != null || watchedOn != null || comment != null;

  bool isMarked(ShelfMark mark) => _marks.containsKey(mark);

  /// Nulo quando o título não tem a [mark].
  DateTime? markedAt(ShelfMark mark) => _marks[mark];

  /// Vazio quando a [mark] é a única: o título sai da Estante.
  Set<ShelfMark> marksWithout(ShelfMark mark) =>
      _marks.keys.where((m) => m != mark).toSet();

  /// Se o documento continua sem a [mark]: com outra marca ou numa lista.
  /// Senão, tirar a [mark] apaga o documento.
  bool staysWithoutMark(ShelfMark mark) =>
      marksWithout(mark).isNotEmpty || _lists.isNotEmpty;

  bool isInList(String listId) => _lists.containsKey(listId);

  Set<String> get listIds => _lists.keys.toSet();

  /// Nulo quando o filme não está na lista [listId].
  DateTime? addedToListAt(String listId) => _lists[listId];

  /// Se o documento continua fora da lista [listId]: com uma marca ou em
  /// outra lista. Senão, tirar o filme da lista apaga o documento.
  bool staysWithoutList(String listId) =>
      _marks.isNotEmpty || _lists.keys.any((id) => id != listId);

  /// Se tirar a [mark] apaga a nota, o dia ou o comentário: a UI avisa antes.
  bool losesPersonalDataWithout(ShelfMark mark) =>
      mark == ShelfMark.watched && _hasPersonalData;

  /// Vencida, a cópia é renovada com o TMDB antes de aparecer como atual.
  bool isCopyExpired(DateTime now) => !now.isBefore(cachedAt.add(copyMaxAge));

  @override
  bool operator ==(Object other) =>
      other is ShelfTitle &&
      other.copy == copy &&
      other.cachedAt == cachedAt &&
      other.rating == rating &&
      other.watchedOn == watchedOn &&
      other.comment == comment &&
      other._marks.length == _marks.length &&
      _marks.entries.every((e) => other._marks[e.key] == e.value) &&
      other._lists.length == _lists.length &&
      _lists.entries.every((e) => other._lists[e.key] == e.value);

  @override
  int get hashCode => Object.hash(
    copy,
    cachedAt,
    rating,
    watchedOn,
    comment,
    Object.hashAllUnordered(_marks.entries.map((e) => (e.key, e.value))),
    Object.hashAllUnordered(_lists.entries.map((e) => (e.key, e.value))),
  );
}
