import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/firestore/user_data_write_lock.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/shelf_entry.dart';
import '../../domain/entities/shelf_mark.dart';
import '../../domain/entities/shelf_page.dart';
import '../../domain/entities/shelf_title.dart';
import '../../domain/entities/title_copy.dart';
import '../../domain/entities/watched_on.dart';
import '../../domain/repositories/shelf_repository.dart';
import '../gateways/shelf_gateway.dart';
import '../models/shelf_title_model.dart';
import 'firestore_support.dart';

/// A Estante no Firestore, sempre no `uid` de quem está logado na hora da
/// chamada (decisão 013).
class FirestoreShelfRepository implements ShelfRepository {
  FirestoreShelfRepository({
    required this._gateway,
    required this._currentUid,
    required this._writeLock,
  });

  final ShelfGateway _gateway;

  /// Ligada pela exclusão da conta enquanto ela apaga os documentos.
  final UserDataWriteLock _writeLock;

  /// Nulo sem ninguém logado.
  final String? Function() _currentUid;

  @override
  Stream<ShelfEntry> watchTitle(int titleId) {
    final uid = _currentUid();
    if (uid == null) return Stream.error(const SignInRequiredFailure());
    // O model monta um `TitleCopy`, que lançaria `ArgumentError` cru no
    // stream; um id fora das regras nunca tem documento.
    if (titleId < 1 || titleId > TitleCopy.maxTitleId) {
      return Stream.error(const UnexpectedFailure('titleId fora das regras'));
    }
    return _track(
      _gateway
          .watchTitle(uid, titleId)
          .transform(
            StreamTransformer<Map<String, Object?>, ShelfEntry>.fromHandlers(
              handleData: (data, sink) {
                try {
                  sink.add(ShelfTitleModel.fromDocument(titleId, data));
                } on FormatException {
                  sink.addError(
                    const UnexpectedFailure('documento da Estante ilegível'),
                  );
                }
              },
              handleError: _translateError,
            ),
          ),
    );
  }

  @override
  Stream<ShelfPage> watchShelf(ShelfMark mark, {required int limit}) =>
      _watchPage(
        limit,
        (uid) => _gateway.watchShelf(uid, ShelfTitleModel.fieldOf(mark), limit),
      );

  @override
  Stream<ShelfPage> watchRated(Rating minimum, {required int limit}) =>
      _watchPage(
        limit,
        (uid) => _gateway.watchAtLeast(
          uid,
          ShelfTitleModel.ratingField,
          minimum.halfStars,
          limit,
        ),
      );

  Stream<ShelfPage> _watchPage(
    int limit,
    Stream<List<ShelfDocument>> Function(String uid) watch,
  ) {
    if (limit < 1) throw ArgumentError.value(limit, 'limit', 'menor que 1');
    final uid = _currentUid();
    if (uid == null) return Stream.error(const SignInRequiredFailure());
    return _track(
      watch(uid).transform(
        StreamTransformer<List<ShelfDocument>, ShelfPage>.fromHandlers(
          handleData: (documents, sink) =>
              sink.add(ShelfTitleModel.pageFrom(documents, limit: limit)),
          handleError: _translateError,
        ),
      ),
    );
  }

  static void _translateError<T>(
    Object error,
    StackTrace stackTrace,
    EventSink<T> sink,
  ) => sink.addError(firestoreFailure(error), stackTrace);

  final _watches = OpenWatches();

  Stream<T> _track<T>(Stream<T> source) => _watches.track(source);

  @visibleForTesting
  int get openStreamCount => _watches.count;

  /// Além do contrato, o Firestore deixa de ser ouvido antes do
  /// `terminate()`.
  @override
  Future<void> closeStreams() => _watches.closeAll();

  @override
  Future<void> addMark(TitleCopy copy, ShelfMark mark) => _write(
    (uid) => _gateway.mergeTitle(
      uid,
      copy.titleId,
      ShelfTitleModel.markFields(copy, mark),
    ),
  );

  @override
  Future<void> removeMark(ShelfTitle title, ShelfMark mark) => _write((uid) {
    final titleId = title.copy.titleId;
    if (!title.staysWithoutMark(mark)) return _delete(uid, titleId);
    return _unmark(uid, titleId, mark);
  });

  /// O [title] do aparelho pode estar velho (decisão 013, corrida aceita).
  /// Se no servidor a [mark] já era o único motivo do documento (sem outra
  /// marca nem lista, decisão 019), as regras o negam, e o delete termina o
  /// que o desmarcar queria.
  Future<void> _unmark(String uid, int titleId, ShelfMark mark) async {
    try {
      await _gateway.updateTitle(
        uid,
        titleId,
        ShelfTitleModel.unmarkFields(mark),
      );
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'not-found':
          return;
        case 'permission-denied':
          return _delete(uid, titleId);
        default:
          rethrow;
      }
    }
  }

  /// Um documento que já sumiu (outro aparelho tirou a última marca) é o
  /// que o desmarcar queria.
  Future<void> _delete(String uid, int titleId) async {
    try {
      await _gateway.deleteTitle(uid, titleId);
    } on FirebaseException catch (e) {
      if (e.code != 'not-found') rethrow;
    }
  }

  @override
  Future<void> renewCopy(TitleCopy copy) => _write(
    // O título saiu da Estante enquanto a cópia nova vinha do TMDB.
    (uid) =>
        _updateIfPresent(uid, copy.titleId, ShelfTitleModel.copyFields(copy)),
  );

  @override
  Future<void> rate(ShelfTitle title, Rating rating) =>
      _writePersonal(title, ShelfTitleModel.ratingFields(rating));

  @override
  Future<void> clearRating(ShelfTitle title) =>
      _writePersonal(title, ShelfTitleModel.noRatingFields());

  @override
  Future<void> setWatchedOn(ShelfTitle title, WatchedOn day) =>
      _writePersonal(title, ShelfTitleModel.watchedOnFields(day));

  @override
  Future<void> clearWatchedOn(ShelfTitle title) =>
      _writePersonal(title, ShelfTitleModel.noWatchedOnFields());

  @override
  Future<void> setComment(ShelfTitle title, Comment comment) =>
      _writePersonal(title, ShelfTitleModel.commentFields(comment));

  @override
  Future<void> clearComment(ShelfTitle title) =>
      _writePersonal(title, ShelfTitleModel.noCommentFields());

  /// A nota, o dia e o comentário só existem com o Assistido (decisões 018 e
  /// 029). O `update`
  /// não recria o documento de um título que saiu da Estante.
  Future<void> _writePersonal(
    ShelfTitle title,
    Map<String, FieldWrite> fields,
  ) {
    if (!title.isMarked(ShelfMark.watched)) {
      throw ArgumentError('nota, dia e comentário só no assistido', 'title');
    }
    return _write((uid) => _updateIfPresent(uid, title.copy.titleId, fields));
  }

  Future<void> _updateIfPresent(
    String uid,
    int titleId,
    Map<String, FieldWrite> fields,
  ) async {
    try {
      await _gateway.updateTitle(uid, titleId, fields);
    } on FirebaseException catch (e) {
      if (e.code != 'not-found') rethrow;
    }
  }

  /// Um `Error` é bug e sobe como está, para o relatório de erros.
  Future<void> _write(Future<void> Function(String uid) write) async {
    final uid = _currentUid();
    if (uid == null) throw const SignInRequiredFailure();
    if (_writeLock.isLocked) {
      throw const UnexpectedFailure('shelf: exclusão da conta em andamento');
    }
    try {
      await write(uid);
    } on Exception catch (error) {
      throw firestoreFailure(error);
    }
  }
}
