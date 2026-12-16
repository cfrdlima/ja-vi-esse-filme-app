/// Caminhos do app. Ficam fora do `app_router.dart` para as telas poderem
/// navegar sem importar o router, que importa as telas.
abstract final class AppRoutes {
  static const discover = '/descobrir';
  static const search = '/buscar';
  static const shelf = '/estante';
  static const profile = '/perfil';
  static const about = '$profile/sobre';

  /// A escolha dos serviços de streaming, pelo Perfil ou pelo filtro da
  /// Buscar.
  static const profileStreamings = '$profile/streamings';
  static const searchStreamings = '$search/streamings';

  static const discoverStreamings = '$discover/streamings';

  /// "O que ver hoje?", o sorteio de um filme ou de uma série.
  static const drawMovie = '$discover/sortear/filmes';
  static const drawSeries = '$discover/sortear/series';

  /// A lista personalizada [listId], empilhada na aba Estante (decisão 019).
  static String shelfList(String listId) => '$shelf/listas/$listId';

  /// Detalhes do filme [id] sobre [originPath]: [discover], [search], [shelf]
  /// ou uma [shelfList]. A barra das abas fica visível, e o voltar devolve a
  /// tela de origem.
  static String movieDetails(String originPath, int id) =>
      '$originPath/filme/$id';

  /// Detalhes da série [id] sobre [originPath]: as mesmas origens do
  /// filme. As listas são só de filmes (decisão 026), mas a página de uma
  /// pessoa leva de um filme da lista a uma série.
  static String seriesDetails(String originPath, int id) =>
      '$originPath/serie/$id';

  /// Página da pessoa [id] do elenco sobre [originPath], como nos Detalhes.
  static String person(String originPath, int id) => '$originPath/pessoa/$id';

  /// Os episódios da temporada [number] da série [seriesId].
  static String season(String originPath, int seriesId, int number) =>
      '${seriesDetails(originPath, seriesId)}/temporada/$number';

  /// A grade de um gênero, empilhada na Buscar. O [genre] é o nome do
  /// `MovieGenre`, para este arquivo não depender das features.
  static String movieGenre(String genre) => '$search/genero/filmes/$genre';

  /// Como [movieGenre], com o nome do `SeriesGenre`.
  static String seriesGenre(String genre) => '$search/genero/series/$genre';

  /// O lugar do gênero na rota da grade com todos eles.
  static const allGenres = 'todos';
  static const allMovies = '$search/genero/filmes/$allGenres';
  static const allSeries = '$search/genero/series/$allGenres';
}
