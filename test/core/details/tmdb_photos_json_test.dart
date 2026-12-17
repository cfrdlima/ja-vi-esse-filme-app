import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/tmdb_details_json.dart';
import 'package:ja_vi_esse_filme/features/movies/data/models/movie_details_model.dart';
import 'package:ja_vi_esse_filme/features/series/data/models/series_details_model.dart';

void main() {
  Map<String, Object?> withBackdrops(List<Object?> backdrops) => {
    'id': 1,
    'images': {'backdrops': backdrops},
  };

  test('deve trazer os caminhos na ordem do TMDB, sem repetir', () {
    expect(
      TmdbDetailsJson.photos(
        withBackdrops([
          {'file_path': '/a.jpg', 'iso_639_1': null},
          {'file_path': '/b.jpg'},
          {'file_path': '/a.jpg'},
        ]),
      ),
      ['/a.jpg', '/b.jpg'],
    );
  });

  test('deve pular imagem com texto e caminho inválido', () {
    expect(
      TmdbDetailsJson.photos(
        withBackdrops([
          {'file_path': '/texto.jpg', 'iso_639_1': 'en'},
          {'file_path': '//outro.host/x.jpg'},
          {'file_path': null},
          'lixo',
        ]),
      ),
      isEmpty,
    );
  });

  test('deve tolerar a resposta sem imagens', () {
    expect(TmdbDetailsJson.photos({'id': 1}), isEmpty);
  });

  test('filmes e séries devem ter no máximo dez', () {
    final json = withBackdrops([
      for (var i = 0; i < 30; i++) {'file_path': '/$i.jpg'},
    ]);

    expect(
      [
        MovieDetailsModel.fromJson(json).toEntity().photos.length,
        SeriesDetailsModel.fromJson(json).toEntity().photos.length,
      ],
      [10, 10],
    );
  });
}
