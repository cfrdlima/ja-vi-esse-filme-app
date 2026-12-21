import '../entities/comment.dart';
import '../entities/rating.dart';
import '../entities/shelf_entry.dart';
import '../entities/shelf_mark.dart';
import '../entities/shelf_page.dart';
import '../entities/shelf_title.dart';
import '../entities/title_copy.dart';
import '../entities/watched_on.dart';

/// As marcas do usuário logado em `users/{uid}/movies/{titleId}` ou
/// `series/{titleId}`: cada instância cuida só dos filmes ou só das séries
/// (decisões 010, 013 e 026). As falhas são as de `core/error/failures.dart`; a camada
/// `data` traduz os erros do SDK sem repassar a `message` da exceção.
///
/// Sem ninguém logado, tudo falha com `SignInRequiredFailure`.
///
/// **Offline, as escritas não falham:** o Firestore aplica a mudança no
/// aparelho, o [watchTitle] já a emite, e o future só completa quando o
/// servidor confirma, o que pode demorar horas. A UI mostra a marca pelo
/// [watchTitle] e não espera o future para sair do "carregando"; trata só
/// o erro dele, que chega quando o servidor recusa.
abstract interface class ShelfRepository {
  /// Emite se o filme [titleId] está na Estante ao assinar e a cada mudança,
  /// inclusive as feitas offline, que o Firestore aplica antes no aparelho.
  ///
  /// O stream pode emitir erro com `NetworkFailure` ou `UnexpectedFailure`.
  Stream<ShelfEntry> watchTitle(int titleId);

  /// Emite os filmes com a [mark], a marca mais recente primeiro, até o
  /// [limit], ao assinar e a cada mudança, como o [watchTitle]. Para ver
  /// mais, assine de novo com um [limit] maior: a página inteira continua ao
  /// vivo, sem filmes repetidos ou pulados.
  ///
  /// Lança [ArgumentError] com [limit] menor que 1. O stream pode emitir
  /// erro com `NetworkFailure` ou `UnexpectedFailure`.
  Stream<ShelfPage> watchShelf(ShelfMark mark, {required int limit});

  /// Emite os títulos assistidos com a nota pessoal de [minimum] para cima, a
  /// maior nota primeiro. O resto é como no [watchShelf].
  Stream<ShelfPage> watchRated(Rating minimum, {required int limit});

  /// Põe a [mark] no filme com a hora do servidor e regrava a [copy] do TMDB,
  /// o que renova o prazo dela. Cria o documento se ele não existir.
  ///
  /// Pode falhar com `RateLimitFailure` (cota esgotada), `NetworkFailure`
  /// (só se o servidor recusar por prazo, nunca por estar offline) ou
  /// `UnexpectedFailure`.
  Future<void> addMark(TitleCopy copy, ShelfMark mark);

  /// Tira a [mark] do [title]. Se ela for a única, apaga o documento, e o
  /// filme sai da Estante. Tirar o Assistido apaga também a nota, o dia
  /// (decisão 018) e o comentário (decisão 029). Um documento que já não existe conta como
  /// sucesso, e a [mark] que já era a única no servidor (o [title] estava
  /// velho) também apaga o documento.
  ///
  /// As mesmas falhas do [addMark].
  Future<void> removeMark(ShelfTitle title, ShelfMark mark);

  /// Dá a [rating] ao [title] (decisão 018) sem mexer nas marcas nem na
  /// cópia. Um documento que não existe mais conta como sucesso: o filme
  /// saiu da Estante, e a nota não o recria.
  ///
  /// Lança [ArgumentError] se o [title] não tem a marca Assistido. As
  /// mesmas falhas do [addMark].
  Future<void> rate(ShelfTitle title, Rating rating);

  /// Tira a nota do [title], como o [rate].
  Future<void> clearRating(ShelfTitle title);

  /// Grava o [day] em que o usuário assistiu ao [title], como o [rate]. O
  /// dia no futuro é recusado antes, pelo `ChooseWatchedOn`.
  Future<void> setWatchedOn(ShelfTitle title, WatchedOn day);

  /// Tira o dia em que o usuário assistiu ao [title], como o [rate].
  Future<void> clearWatchedOn(ShelfTitle title);

  /// Grava o [comment] da pessoa sobre o [title] (decisão 029), como o
  /// [rate].
  Future<void> setComment(ShelfTitle title, Comment comment);

  /// Apaga o comentário do [title], como o [rate].
  Future<void> clearComment(ShelfTitle title);

  /// Regrava só a cópia do TMDB e o `cachedAt`, sem mexer nas marcas, para
  /// renovar o prazo de uma cópia vencida (decisão 013). Um documento que
  /// não existe mais conta como sucesso: o filme saiu da Estante.
  ///
  /// As mesmas falhas do [addMark].
  Future<void> renewCopy(TitleCopy copy);

  /// Encerra os streams do [watchTitle], do [watchShelf] e do [watchRated] ainda abertos:
  /// quem ouve recebe o fim. O logout chama isso antes de limpar o cache
  /// (decisão 010).
  Future<void> closeStreams();
}
