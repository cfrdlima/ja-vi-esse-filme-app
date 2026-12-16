/// Caminhos do app. Ficam fora do `app_router.dart` para as telas poderem
/// navegar sem importar o router, que importa as telas.
abstract final class AppRoutes {
  static const discover = '/descobrir';
  static const search = '/buscar';
  static const shelf = '/estante';
  static const profile = '/perfil';
  static const about = '$profile/sobre';

  /// A lista personalizada [listId], empilhada na aba Estante (decisão 019).
  static String shelfList(String listId) => '$shelf/listas/$listId';

  /// Detalhes do filme [id] sobre [originPath]: [discover], [search], [shelf]
  /// ou uma [shelfList]. A barra das abas fica visível, e o voltar devolve a
  /// tela de origem.
  static String movieDetails(String originPath, int id) =>
      '$originPath/filme/$id';

  /// Detalhes da série [id] sobre [originPath]: [discover], [search] ou
  /// [shelf]. As listas são só de filmes (decisão 026).
  static String seriesDetails(String originPath, int id) =>
      '$originPath/serie/$id';
}
