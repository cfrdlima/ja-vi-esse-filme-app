import '../../../../core/details/details_notifier.dart';
import '../../domain/entities/series_details.dart';
import '../../domain/repositories/series_repository.dart';

/// Detalhes de uma série.
class SeriesDetailsNotifier extends DetailsNotifier<SeriesDetails> {
  SeriesDetailsNotifier({required this._repository, required int? seriesId})
    : super(seriesId);

  final SeriesRepository _repository;

  @override
  Future<SeriesDetails> fetch(int id) => _repository.details(id);
}
