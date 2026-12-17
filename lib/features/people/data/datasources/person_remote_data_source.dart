import '../../../../core/details/tmdb_details_json.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/tmdb_client.dart';
import '../../../../core/network/tmdb_json.dart';
import '../../../../core/network/tmdb_page.dart';
import '../../../../core/search/search_query.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/person_summary.dart';
import '../models/person_model.dart';

/// Pessoas do TMDB. O [TmdbClient] já converte status e erros de rede em
/// falhas tipadas; aqui só o JSON vira entidade.
class PersonRemoteDataSource {
  PersonRemoteDataSource({required this._client});

  final TmdbClient _client;

  /// A pessoa com tudo o que a página mostra no mesmo pedido.
  Future<Person> person(int id) async {
    final json = await _client.get(
      'person/$id',
      query: {'append_to_response': 'combined_credits,translations'},
    );
    try {
      return PersonModel.fromJson(json).toEntity();
    } on FormatException {
      throw const UnexpectedFailure('pessoa sem id');
    }
  }

  /// Só a primeira página: quem busca uma pessoa a reconhece entre as mais
  /// conhecidas, ou escreve o nome inteiro.
  Future<List<PersonSummary>> search(SearchQuery query) async {
    final json = await _client.get(
      'search/person',
      query: {'query': query.text, 'include_adult': 'false'},
    );
    return _distinct(parseTmdbItems(json['results'], _summary));
  }

  static const _maxTrending = 10;
  static final _latinLetter = RegExp(r'\p{Script=Latin}', unicode: true);

  Future<List<PersonSummary>> trending() async {
    final json = await _client.get('trending/person/week');
    final actors = parseTmdbItems(json['results'], (person) {
      // Este endpoint não aceita o `include_adult` da busca.
      if (person['adult'] == true ||
          person['known_for_department'] != 'Acting') {
        throw const FormatException('fora dos atores em alta');
      }
      final actor = _summary(person);
      // O `pt-BR` não traduz nomes: um ator coreano pode vir só em hangul.
      if (!_latinLetter.hasMatch(actor.name)) {
        throw const FormatException('nome em outro alfabeto');
      }
      return actor;
    });
    return _distinct(actors).take(_maxTrending).toList();
  }

  static List<PersonSummary> _distinct(List<PersonSummary> people) {
    final seen = <int>{};
    return [
      for (final person in people)
        if (seen.add(person.id)) person,
    ];
  }

  // Um nome de filme também acha homônimos que ninguém conhece. Sem foto ou
  // sem trabalho conhecido, a pessoa só ocuparia lugar.
  static PersonSummary _summary(Map<String, Object?> json) {
    final id = json['id'];
    final name = TmdbJson.nonEmpty(json['name']);
    final photo = TmdbJson.imagePath(json['profile_path']);
    if (id is! int ||
        name == null ||
        photo == null ||
        TmdbDetailsJson.objects(json['known_for']).isEmpty) {
      throw const FormatException('pessoa sem o mínimo para a busca');
    }
    return PersonSummary(id: id, name: name, photoPath: photo);
  }
}
