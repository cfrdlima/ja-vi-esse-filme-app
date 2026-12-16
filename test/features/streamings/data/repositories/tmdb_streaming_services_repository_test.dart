import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ja_vi_esse_filme/core/config/app_config.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/network/tmdb_client.dart';
import 'package:ja_vi_esse_filme/features/streamings/data/repositories/tmdb_streaming_services_repository.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  late List<Uri> requests;

  setUp(() => requests = []);

  TmdbStreamingServicesRepository repositoryWith(
    http.Response Function(Uri url) respond,
  ) => TmdbStreamingServicesRepository(
    client: TmdbClient(
      httpClient: MockClient((request) async {
        requests.add(request.url);
        return respond(request.url);
      }),
      config: AppConfig(
        tmdbReadToken: 'token-de-teste',
        tmdbBaseUrl: Uri.parse('https://api.themoviedb.org/3'),
      ),
    ),
  );

  http.Response fixtures(Uri url) => http.Response(
    readFixture(
      url.path.endsWith('/tv')
          ? 'watch_providers_tv.json'
          : 'watch_providers_movie.json',
    ),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  test('deve pedir os serviços de filmes e de séries no Brasil', () async {
    await repositoryWith(fixtures).available();

    expect(
      {
        for (final url in requests)
          (url.path, url.queryParameters['watch_region']),
      },
      {('/3/watch/providers/movie', 'BR'), ('/3/watch/providers/tv', 'BR')},
    );
  });

  test('deve juntar sem repetir, na ordem de destaque no Brasil, sem o plano '
      'com anúncios', () async {
    final services = await repositoryWith(fixtures).available();

    expect(
      [for (final service in services) service.name],
      ['Crunchyroll', 'Netflix', 'Amazon Prime Video', 'Sem prioridade'],
    );
  });

  test('deve tolerar a resposta sem a lista', () async {
    final services = await repositoryWith(
      (_) => http.Response('{"results": null}', 200),
    ).available();

    expect(services, isEmpty);
  });

  test('a falha de um dos pedidos deve subir tipada', () async {
    await expectLater(
      repositoryWith(
        (url) =>
            url.path.endsWith('/tv') ? http.Response('{}', 429) : fixtures(url),
      ).available(),
      throwsA(isA<RateLimitFailure>()),
    );
  });
}
