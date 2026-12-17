import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ja_vi_esse_filme/core/config/app_config.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/core/network/tmdb_client.dart';
import 'package:ja_vi_esse_filme/core/search/search_query.dart';
import 'package:ja_vi_esse_filme/features/people/data/datasources/person_remote_data_source.dart';
import 'package:ja_vi_esse_filme/features/people/data/repositories/tmdb_person_repository.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  late List<http.Request> requests;

  TmdbPersonRepository repositoryWith(String body, [int status = 200]) =>
      TmdbPersonRepository(
        remote: PersonRemoteDataSource(
          client: TmdbClient(
            httpClient: MockClient((request) async {
              requests.add(request);
              return http.Response(
                body,
                status,
                headers: {'content-type': 'application/json; charset=utf-8'},
              );
            }),
            config: AppConfig(
              tmdbReadToken: 'token-de-teste',
              tmdbBaseUrl: Uri.parse('https://api.themoviedb.org/3'),
            ),
          ),
        ),
      );

  setUp(() => requests = []);

  test('deve devolver a pessoa do id pedido', () async {
    final person = await repositoryWith(
      readFixture('person_full.json'),
    ).person(12930);

    expect(
      (person.name, requests.single.url.path),
      ('Sônia Braga', '/3/person/12930'),
    );
  });

  test('deve pedir os créditos e as traduções no mesmo pedido', () async {
    await repositoryWith(readFixture('person_full.json')).person(12930);

    expect(
      requests.single.url.queryParameters['append_to_response'],
      'combined_credits,translations',
    );
  });

  test('deve recusar id menor que 1 sem chamar o TMDB', () async {
    await expectLater(
      () => repositoryWith('{}').person(0),
      throwsA(isA<RangeError>()),
    );
    expect(requests, isEmpty);
  });

  test('deve avisar que a pessoa não existe', () {
    expect(
      repositoryWith(readFixture('tmdb_error_404.json'), 404).person(1),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('deve tratar a resposta sem id como falha inesperada', () {
    expect(
      repositoryWith('{"name":"A"}').person(1),
      throwsA(isA<UnexpectedFailure>()),
    );
  });

  group('search', () {
    test('deve buscar o termo sem conteúdo adulto', () async {
      await repositoryWith(
        readFixture('search_person_page1.json'),
      ).search(SearchQuery('tom hanks'));

      final url = requests.single.url;
      expect(
        (
          url.path,
          url.queryParameters['query'],
          url.queryParameters['include_adult'],
        ),
        ('/3/search/person', 'tom hanks', 'false'),
      );
    });

    test('deve trazer sem repetir só quem tem foto e trabalhos', () async {
      final people = await repositoryWith(
        readFixture('search_person_page1.json'),
      ).search(SearchQuery('tom hanks'));

      expect(
        [
          for (final person in people)
            (person.id, person.name, person.photoPath),
        ],
        [(31, 'Tom Hanks', '/tom.jpg')],
      );
    });

    test('deve tolerar a resposta sem lista', () async {
      expect(await repositoryWith('{}').search(SearchQuery('tom')), isEmpty);
    });

    test('a falha deve subir tipada', () async {
      await expectLater(
        repositoryWith('{}', 429).search(SearchQuery('tom')),
        throwsA(isA<RateLimitFailure>()),
      );
    });
  });

  group('trending', () {
    String item(int id, {String more = ''}) =>
        '{"id":$id,"name":"P$id","profile_path":"/p$id.jpg",'
        '"known_for_department":"Acting","known_for":[{"id":1}]$more}';

    test('deve pedir os da semana', () async {
      await repositoryWith('{"results":[]}').trending();

      expect(requests.single.url.path, '/3/trending/person/week');
    });

    test('deve trazer só atores com foto e trabalhos, sem adulto', () async {
      final people = await repositoryWith(
        '{"results":[${item(1)},'
        '${item(2, more: ',"known_for_department":"Directing"')},'
        '${item(3, more: ',"adult":true')},'
        '${item(4, more: ',"profile_path":null')},'
        '${item(5, more: ',"known_for":[]')},${item(6)},${item(1)}]}',
      ).trending();

      expect([for (final person in people) person.id], [1, 6]);
    });

    test('deve pular o nome que não está no nosso alfabeto', () async {
      final people = await repositoryWith(
        '{"results":[${item(1, more: ',"name":"윤율"')},'
        '${item(3, more: ',"name":"윤율 B"')},'
        '${item(2, more: ',"name":"Sônia Braga"')}]}',
      ).trending();

      expect([for (final person in people) person.id], [2]);
    });

    test('deve trazer no máximo dez', () async {
      final people = await repositoryWith(
        '{"results":[${[for (var i = 1; i <= 20; i++) item(i)].join(',')}]}',
      ).trending();

      expect(people.length, 10);
    });

    test('a falha deve subir tipada', () async {
      await expectLater(
        repositoryWith('{}', 429).trending(),
        throwsA(isA<RateLimitFailure>()),
      );
    });
  });
}
