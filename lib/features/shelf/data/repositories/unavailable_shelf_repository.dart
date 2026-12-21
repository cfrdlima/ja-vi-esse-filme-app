import '../../../../core/error/failures.dart';
import '../../domain/entities/comment.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/shelf_entry.dart';
import '../../domain/entities/shelf_mark.dart';
import '../../domain/entities/shelf_page.dart';
import '../../domain/entities/shelf_title.dart';
import '../../domain/entities/title_copy.dart';
import '../../domain/entities/watched_on.dart';
import '../../domain/repositories/shelf_repository.dart';

/// A Estante quando o Firebase não subiu. A conta, nesse caso, é a
/// `UnavailableAuthRepository`, sempre deslogada; por isso tudo falha como
/// o contrato manda sem ninguém logado.
final class UnavailableShelfRepository implements ShelfRepository {
  const UnavailableShelfRepository();

  @override
  Stream<ShelfEntry> watchTitle(int titleId) =>
      Stream.error(const SignInRequiredFailure());

  @override
  Stream<ShelfPage> watchShelf(ShelfMark mark, {required int limit}) =>
      Stream.error(const SignInRequiredFailure());

  @override
  Stream<ShelfPage> watchRated(Rating minimum, {required int limit}) =>
      Stream.error(const SignInRequiredFailure());

  @override
  Future<void> addMark(TitleCopy copy, ShelfMark mark) async =>
      throw const SignInRequiredFailure();

  @override
  Future<void> removeMark(ShelfTitle title, ShelfMark mark) async =>
      throw const SignInRequiredFailure();

  @override
  Future<void> renewCopy(TitleCopy copy) async =>
      throw const SignInRequiredFailure();

  @override
  Future<void> rate(ShelfTitle title, Rating rating) async =>
      throw const SignInRequiredFailure();

  @override
  Future<void> clearRating(ShelfTitle title) async =>
      throw const SignInRequiredFailure();

  @override
  Future<void> setWatchedOn(ShelfTitle title, WatchedOn day) async =>
      throw const SignInRequiredFailure();

  @override
  Future<void> clearWatchedOn(ShelfTitle title) async =>
      throw const SignInRequiredFailure();

  @override
  Future<void> setComment(ShelfTitle title, Comment comment) async =>
      throw const SignInRequiredFailure();

  @override
  Future<void> clearComment(ShelfTitle title) async =>
      throw const SignInRequiredFailure();

  /// Os streams daqui já nascem com erro: não há stream
  /// para fechar.
  @override
  Future<void> closeStreams() async {}
}
