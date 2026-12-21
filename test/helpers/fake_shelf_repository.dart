import 'dart:async';

import 'package:ja_vi_esse_filme/core/media/by_media_kind.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/comment.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/rating.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_entry.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_mark.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_page.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_title.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/title_copy.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/watched_on.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/repositories/shelf_repository.dart';

/// Uma escrita que o teste completa quando quiser, como o Firestore offline,
/// em que o future só completa quando o servidor confirma.
final class FakeShelfWrite {
  FakeShelfWrite._(this.mark, {required this.movie, required this.copy});

  final ShelfMark mark;

  /// O filme passado ao `removeMark`; nulo num `addMark`.
  final ShelfTitle? movie;

  /// A cópia passada ao `addMark`; nula num `removeMark`.
  final TitleCopy? copy;

  final _completer = Completer<void>();

  bool get isAdd => copy != null;

  void complete() => _completer.complete();

  void fail(Object error) => _completer.completeError(error);
}

/// Uma escrita da nota, do dia ou do comentário (decisões 018 e 029), pendente como a
/// [FakeShelfWrite]. O [value] é a `Rating`, o `WatchedOn` ou o `Comment` gravado, e é
/// nulo quando a escrita tira o campo.
final class FakePersonalWrite {
  FakePersonalWrite._(this.field, {required this.movie, required this.value});

  final PersonalField field;
  final ShelfTitle movie;
  final Object? value;

  final _completer = Completer<void>();

  void complete() => _completer.complete();

  void fail(Object error) => _completer.completeError(error);
}

enum PersonalField { rating, watchedOn, comment }

/// Estante controlada pelo teste: cada `watchTitle` abre um stream que o
/// teste alimenta por [emit] e [emitError], e cada escrita fica pendente em
/// [writes] até o teste completá-la.
class FakeShelfRepository implements ShelfRepository {
  final List<StreamController<ShelfEntry>> _watches = [];
  final List<int> watchedTitleIds = [];
  final List<FakeShelfWrite> writes = [];

  int get watchCalls => _watches.length;

  /// Se o último `watchTitle` ainda tem alguém ouvindo.
  bool get isWatching => _watches.isNotEmpty && _watches.last.hasListener;

  /// Quantos dos streams abertos ainda têm alguém ouvindo.
  int get activeWatches => _watches.where((w) => w.hasListener).length;

  void emit(ShelfEntry entry) => _watches.last.add(entry);

  void emitError(Object error) => _watches.last.addError(error);

  /// Encerra o último stream, como o `closeStreams()` do logout.
  void endWatch() => unawaited(_watches.last.close());

  @override
  Stream<ShelfEntry> watchTitle(int movieId) {
    watchedTitleIds.add(movieId);
    final controller = StreamController<ShelfEntry>();
    _watches.add(controller);
    return controller.stream;
  }

  final List<StreamController<ShelfPage>> _shelves = [];

  /// A marca e o limite de cada `watchShelf`, em ordem.
  final List<({ShelfMark mark, int limit})> shelfCalls = [];

  /// Quantos streams do `watchShelf` ainda têm alguém ouvindo.
  int get activeShelves => _shelves.where((s) => s.hasListener).length;

  /// Alimenta o último `watchShelf`.
  void emitShelf(ShelfPage page) => _shelves.last.add(page);

  void emitShelfError(Object error) => _shelves.last.addError(error);

  /// Encerra o último `watchShelf`, como o `closeStreams()` do logout.
  void endShelf() => unawaited(_shelves.last.close());

  @override
  Stream<ShelfPage> watchShelf(ShelfMark mark, {required int limit}) {
    shelfCalls.add((mark: mark, limit: limit));
    final controller = StreamController<ShelfPage>();
    _shelves.add(controller);
    return controller.stream;
  }

  /// A nota mínima e o limite de cada `watchRated`, em ordem. O stream dele
  /// entra na mesma fila do `watchShelf`.
  final List<({Rating minimum, int limit})> ratedCalls = [];

  @override
  Stream<ShelfPage> watchRated(Rating minimum, {required int limit}) {
    ratedCalls.add((minimum: minimum, limit: limit));
    final controller = StreamController<ShelfPage>();
    _shelves.add(controller);
    return controller.stream;
  }

  @override
  Future<void> addMark(TitleCopy copy, ShelfMark mark) {
    final write = FakeShelfWrite._(mark, movie: null, copy: copy);
    writes.add(write);
    return write._completer.future;
  }

  @override
  Future<void> removeMark(ShelfTitle movie, ShelfMark mark) {
    final write = FakeShelfWrite._(mark, movie: movie, copy: null);
    writes.add(write);
    return write._completer.future;
  }

  final List<FakePersonalWrite> personalWrites = [];

  Future<void> _personal(PersonalField field, ShelfTitle movie, Object? value) {
    final write = FakePersonalWrite._(field, movie: movie, value: value);
    personalWrites.add(write);
    return write._completer.future;
  }

  @override
  Future<void> rate(ShelfTitle movie, Rating rating) =>
      _personal(PersonalField.rating, movie, rating);

  @override
  Future<void> clearRating(ShelfTitle movie) =>
      _personal(PersonalField.rating, movie, null);

  @override
  Future<void> setWatchedOn(ShelfTitle movie, WatchedOn day) =>
      _personal(PersonalField.watchedOn, movie, day);

  @override
  Future<void> clearWatchedOn(ShelfTitle movie) =>
      _personal(PersonalField.watchedOn, movie, null);

  @override
  Future<void> setComment(ShelfTitle movie, Comment comment) =>
      _personal(PersonalField.comment, movie, comment);

  @override
  Future<void> clearComment(ShelfTitle movie) =>
      _personal(PersonalField.comment, movie, null);

  /// As cópias passadas ao `renewCopy`, em ordem.
  final List<TitleCopy> renewedCopies = [];

  /// Com `true`, o `renewCopy` nunca completa, como offline.
  bool holdRenewals = false;

  @override
  Future<void> renewCopy(TitleCopy copy) {
    renewedCopies.add(copy);
    return holdRenewals ? Completer<void>().future : Future.value();
  }

  var closeStreamsCalls = 0;

  @override
  Future<void> closeStreams() async {
    closeStreamsCalls++;
    close();
  }

  // Sem `await`: o `close()` de um stream sem ouvinte nunca completa.
  void close() {
    for (final watch in [..._watches, ..._shelves]) {
      unawaited(watch.close());
    }
  }
}

/// As duas Estantes de um teste que só usa a dos filmes: a das séries fica
/// vazia e parada.
ByMediaKind<ShelfRepository> onlyMovies(ShelfRepository movies) =>
    ByMediaKind(movies: movies, series: FakeShelfRepository());
