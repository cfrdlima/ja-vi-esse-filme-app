import '../../../../core/details/details_notifier.dart';
import '../../domain/entities/movie_details.dart';
import '../../domain/repositories/movie_repository.dart';

/// Detalhes de um filme.
class MovieDetailsNotifier extends DetailsNotifier<MovieDetails> {
  MovieDetailsNotifier({required this._repository, required int? movieId})
    : super(movieId);

  final MovieRepository _repository;

  @override
  Future<MovieDetails> fetch(int id) => _repository.details(id);
}
