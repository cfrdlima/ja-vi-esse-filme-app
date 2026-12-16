import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/firestore/user_collections.dart';
import '../../../../core/media/media_kind.dart';
import 'firestore_fields.dart';
import 'shelf_gateway.dart';

/// Abre a subcoleção `collection` de `users/{uid}`.
typedef OpenUserCollection =
    CollectionReference<Map<String, dynamic>> Function(
      String uid,
      String collection,
    );

/// O [ShelfGateway] sobre o `cloud_firestore`. Fino de propósito: a regra
/// fica no model e no repositório, que são testados com fakes (decisão 013).
/// Cada instância mexe só na coleção do [MediaKind] dela (decisão 026).
class CloudFirestoreShelfGateway implements ShelfGateway {
  // Pelo `doc(uid)`, e não por um caminho montado em texto: o `AppUser` já
  // recusa `uid` com barra (sessão 019).
  CloudFirestoreShelfGateway({
    required FirebaseFirestore firestore,
    required MediaKind kind,
  }) : this.withCollections(
         kind: kind,
         open: (uid, collection) => firestore
             .collection(UserCollections.users)
             .doc(uid)
             .collection(collection),
       );

  /// Para conferir no teste, sem o plugin, qual coleção cada chamada abre.
  @visibleForTesting
  CloudFirestoreShelfGateway.withCollections({
    required this._kind,
    required this._open,
  });

  final MediaKind _kind;
  final OpenUserCollection _open;

  CollectionReference<Map<String, dynamic>> _titles(String uid) =>
      _open(uid, UserCollections.titles(_kind));

  DocumentReference<Map<String, dynamic>> _title(String uid, int titleId) =>
      _titles(uid).doc('$titleId');

  /// Só o `orderBy`, sem `where`: o Firestore deixa de fora o documento sem
  /// o campo ordenado, e o `isNotEqualTo: null` da 7.1.0 é ignorado em
  /// silêncio (sessão 023).
  @override
  Stream<List<ShelfDocument>> watchShelf(
    String uid,
    String orderField,
    int limit,
  ) => _documentsOf(
    _titles(uid).orderBy(orderField, descending: true).limit(limit),
  );

  /// A desigualdade e a ordem no mesmo campo usam o índice que o Firestore
  /// cria sozinho: não há índice composto para publicar.
  @override
  Stream<List<ShelfDocument>> watchAtLeast(
    String uid,
    String field,
    int minimum,
    int limit,
  ) => _documentsOf(
    _titles(uid)
        .where(field, isGreaterThanOrEqualTo: minimum)
        .orderBy(field, descending: true)
        .limit(limit),
  );

  static Stream<List<ShelfDocument>> _documentsOf(
    Query<Map<String, dynamic>> query,
  ) => query.snapshots().map(
    (snapshot) => [
      for (final document in snapshot.docs)
        (id: document.id, fields: _fieldsOf(document)),
    ],
  );

  @override
  Stream<Map<String, Object?>> watchTitle(String uid, int titleId) =>
      _title(uid, titleId).snapshots().map(_fieldsOf);

  @override
  Future<void> mergeTitle(
    String uid,
    int titleId,
    Map<String, FieldWrite> fields,
  ) => _title(
    uid,
    titleId,
  ).set(FirestoreFields.write(fields), SetOptions(merge: true));

  @override
  Future<void> updateTitle(
    String uid,
    int titleId,
    Map<String, FieldWrite> fields,
  ) => _title(uid, titleId).update(FirestoreFields.write(fields));

  @override
  Future<void> deleteTitle(String uid, int titleId) =>
      _title(uid, titleId).delete();

  static Map<String, Object?> _fieldsOf(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) => FirestoreFields.read(
    snapshot.data(),
    pendingAt: snapshot.metadata.hasPendingWrites
        ? DateTime.now().toUtc()
        : null,
  );
}
