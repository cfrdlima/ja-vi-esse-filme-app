import '../../../../core/details/details_notifier.dart';
import '../../domain/entities/season.dart';
import '../../domain/repositories/series_repository.dart';

/// Os episódios de uma temporada.
class SeasonNotifier extends DetailsNotifier<Season> {
  SeasonNotifier({
    required this._repository,
    required int? seriesId,
    required int? seasonNumber,
  }) : _seasonNumber = seasonNumber ?? SeasonSummary.specialsNumber,
       // Sem um dos dois, o endereço está errado: cai no "não encontrada".
       super(seasonNumber == null ? null : seriesId);

  final SeriesRepository _repository;
  final int _seasonNumber;

  @override
  Future<Season> fetch(int id) => _repository.season(id, _seasonNumber);
}
