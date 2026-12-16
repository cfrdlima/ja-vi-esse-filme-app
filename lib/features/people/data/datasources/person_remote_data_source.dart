import '../../../../core/error/failures.dart';
import '../../../../core/network/tmdb_client.dart';
import '../../domain/entities/person.dart';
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
}
