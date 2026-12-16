import '../../../../core/details/details_notifier.dart';
import '../../domain/entities/movie_saga.dart';
import '../../domain/repositories/movie_repository.dart';

/// A saga de um filme, num pedido à parte dos detalhes dele.
class SagaNotifier extends DetailsNotifier<MovieSaga> {
  SagaNotifier({required this._repository, required int collectionId})
    : super(collectionId);

  final MovieRepository _repository;

  @override
  Future<MovieSaga> fetch(int id) => _repository.saga(id);
}
