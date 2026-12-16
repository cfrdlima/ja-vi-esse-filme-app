import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firestore/user_collections.dart';
import '../../../../core/media/media_kind.dart';

import 'firestore_fields.dart';
import 'shelf_gateway.dart';

/// O [ShelfGateway] sobre o `cloud_firestore`. Fino de propósito: a regra
/// fica no model e no repositório, que são testados com fakes (decisão 013).
/// Cada instância mexe só na coleção do [MediaKind] dela (decisão 026).
class CloudFirestoreShelfGateway implements ShelfGateway {
  CloudFirestoreShelfGateway({required this._firestore, required this._kind});

  final FirebaseFirestore _firestore;
  final MediaKind _kind;

  // Pelo `doc(uid)`, e não por um caminho montado em texto: o `AppUser` já
  // recusa `uid` com barra (sessão 019).
  CollectionReference<Map<String, dynamic>> _titles(String uid) => _firestore
      .collection(UserCollections.users)
      .doc(uid)
      .collection(UserCollections.titles(_kind));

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
  ) => _titles(uid)
      .orderBy(orderField, descending: true)
      .limit(limit)
      .snapshots()
      .map(
        (query) => [
          for (final document in query.docs)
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
