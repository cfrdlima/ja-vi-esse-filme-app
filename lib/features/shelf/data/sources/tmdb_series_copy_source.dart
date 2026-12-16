import '../../../series/domain/repositories/series_repository.dart';
import '../../domain/entities/title_copy.dart';
import '../../domain/repositories/title_copy_source.dart';
import 'title_details_copy.dart';

/// A cópia atual de uma série a partir dos detalhes do TMDB, pelo
/// [SeriesRepository] que os Detalhes já usam.
class TmdbSeriesCopySource implements TitleCopySource {
  TmdbSeriesCopySource({required this._series});

  final SeriesRepository _series;

  @override
  Future<TitleCopy> fetchCopy(int titleId) async =>
      copyFromDetails(titleId, await _series.details(titleId));
}
