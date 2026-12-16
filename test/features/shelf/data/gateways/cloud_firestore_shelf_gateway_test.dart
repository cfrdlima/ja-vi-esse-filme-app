import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/media/media_kind.dart';
import 'package:ja_vi_esse_filme/features/shelf/data/gateways/cloud_firestore_shelf_gateway.dart';
import 'package:ja_vi_esse_filme/features/shelf/data/gateways/shelf_gateway.dart';

/// Para a chamada assim que a coleção é escolhida: o resto é do SDK.
final class _CollectionOpened implements Exception {
  const _CollectionOpened(this.path);

  final String path;
}

void main() {
  const fields = {'watchedAt': ServerTime()};

  final operations = <String, void Function(ShelfGateway)>{
    'watchTitle': (gateway) => gateway.watchTitle('alice', 550),
    'watchShelf': (gateway) => gateway.watchShelf('alice', 'watchedAt', 20),
    'watchAtLeast': (gateway) => gateway.watchAtLeast('alice', 'rating', 8, 20),
    'mergeTitle': (gateway) => gateway.mergeTitle('alice', 550, fields),
    'updateTitle': (gateway) => gateway.updateTitle('alice', 550, fields),
    'deleteTitle': (gateway) => gateway.deleteTitle('alice', 550),
  };

  // O mesmo id do TMDB pode ser um filme e uma série (decisão 026): na
  // coleção errada, marcar um mudaria o outro.
  for (final kind in MediaKind.values) {
    group('CloudFirestoreShelfGateway de ${kind.name}', () {
      for (final MapEntry(key: name, value: call) in operations.entries) {
        test('deve usar a coleção ${kind.name} no $name', () {
          final gateway = CloudFirestoreShelfGateway.withCollections(
            kind: kind,
            open: (uid, collection) =>
                throw _CollectionOpened('$uid/$collection'),
          );

          expect(
            () => call(gateway),
            throwsA(
              isA<_CollectionOpened>().having(
                (opened) => opened.path,
                'path',
                'alice/${kind.name}',
              ),
            ),
          );
        });
      }
    });
  }
}
