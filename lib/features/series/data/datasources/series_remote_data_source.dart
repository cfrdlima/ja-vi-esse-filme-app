import '../../../../core/error/failures.dart';
import '../../../../core/explore/discover_query.dart';
import '../../../../core/explore/title_filter.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/network/tmdb_client.dart';
import '../../../../core/network/tmdb_page.dart';
import '../../../../core/paging/paged_result.dart';
import '../../../../core/search/search_query.dart';
import '../../domain/entities/season.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_category.dart';
import '../../domain/entities/series_details.dart';
import '../../domain/entities/series_genre.dart';
import '../models/season_model.dart';
import '../models/series_details_model.dart';
import '../models/series_model.dart';

/// Séries do TMDB: listas e detalhes. O [TmdbClient] já converte status e
/// erros de rede em falhas tipadas; aqui só o JSON vira entidade.
class SeriesRemoteDataSource {
  SeriesRemoteDataSource({required this._client});

  final TmdbClient _client;

  Future<PagedResult<Series>> byCategory(
    SeriesCategory category, {
    required int page,
  }) async {
    final json = await _client.get(_pathOf(category), query: {'page': '$page'});
    return _parsePage(json);
  }

  Future<PagedResult<Series>> search(
    SearchQuery query, {
    required int page,
  }) async {
    final json = await _client.get(
      'search/tv',
      query: {
        'query': query.text,
        'page': '$page',
        // Explícito, como na busca de filmes: o app é para 13+.
        'include_adult': 'false',
      },
    );
    return _parsePage(json);
  }

  /// Detalhes com tudo o que a tela mostra no mesmo pedido, como nos filmes.
  Future<SeriesDetails> details(int id) async {
    final json = await _client.get(
      'tv/$id',
      query: {
        'append_to_response':
            'aggregate_credits,translations,videos,watch/providers,'
            'content_ratings,recommendations,similar,images',
        // O mesmo filtro dos filmes: só o `language=pt-BR` deixaria a maioria
        // das séries sem trailer.
        'include_video_language': 'pt-BR,pt,en',
        // `null` aqui é o das imagens sem idioma, as que não têm texto.
        'include_image_language': 'null',
      },
    );
    try {
      return SeriesDetailsModel.fromJson(json).toEntity();
    } on FormatException {
      throw const UnexpectedFailure('detalhes da série sem id');
    }
  }

  Future<Season> season(int seriesId, int number) async => SeasonModel.season(
    await _client.get('tv/$seriesId/season/$number'),
    number: number,
  );

  /// Os mais populares primeiro. Sem [genre], todos os gêneros.
  Future<PagedResult<Series>> explore(
    SeriesGenre? genre,
    TitleFilter filter, {
    required int page,
  }) async {
    final genreId = genre == null ? null : _idOf(genre);
    final json = await _client.get(
      'discover/tv',
      query: discoverQuery(
        filter,
        kind: MediaKind.series,
        genreId: genreId,
        page: page,
      ),
    );
    return _parsePage(json);
  }

  static int _idOf(SeriesGenre genre) => switch (genre) {
    SeriesGenre.actionAdventure => 10759,
    SeriesGenre.animation => 16,
    SeriesGenre.comedy => 35,
    SeriesGenre.crime => 80,
    SeriesGenre.documentary => 99,
    SeriesGenre.drama => 18,
    SeriesGenre.family => 10751,
    SeriesGenre.western => 37,
    SeriesGenre.sciFiFantasy => 10765,
    SeriesGenre.warPolitics => 10768,
    SeriesGenre.kids => 10762,
    SeriesGenre.mystery => 9648,
    SeriesGenre.news => 10763,
    SeriesGenre.soap => 10766,
    SeriesGenre.talk => 10767,
    SeriesGenre.reality => 10764,
  };

  String _pathOf(SeriesCategory category) => switch (category) {
    SeriesCategory.trending => 'trending/tv/week',
    SeriesCategory.onTheAir => 'tv/on_the_air',
    SeriesCategory.topRated => 'tv/top_rated',
  };

  PagedResult<Series> _parsePage(Map<String, Object?> json) =>
      parseTmdbPage(json, (item) => SeriesModel.fromJson(item).toEntity());
}
