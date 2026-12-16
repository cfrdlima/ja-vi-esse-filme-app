import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/error/failures.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_details.dart';
import 'package:ja_vi_esse_filme/features/shelf/data/sources/tmdb_series_copy_source.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/title_copy.dart';

import '../../../../helpers/stub_series_repository.dart';

/// Responde os detalhes com [title] e [posterPath], ou falha com [failure].
class _DetailsRepository extends StubSeriesRepository {
  String title = 'Breaking Bad';
  String? posterPath = '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg';
  Failure? failure;
  final List<int> requestedIds = [];

  @override
  Future<SeriesDetails> details(int id) async {
    requestedIds.add(id);
    if (failure case final Failure failure) throw failure;
    return SeriesDetails(
      id: id,
      title: title,
      overview: '',
      posterPath: posterPath,
    );
  }
}

void main() {
  late _DetailsRepository series;
  late TmdbSeriesCopySource source;

  setUp(() {
    series = _DetailsRepository();
    source = TmdbSeriesCopySource(series: series);
  });

  group('TmdbSeriesCopySource', () {
    test('deve buscar os detalhes da série pedida', () async {
      await source.fetchCopy(1396);

      expect(series.requestedIds, [1396]);
    });

    test('deve copiar o título e o pôster dos detalhes', () async {
      final copy = await source.fetchCopy(1396);

      expect(
        copy,
        TitleCopy(
          titleId: 1396,
          title: 'Breaking Bad',
          posterPath: '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg',
        ),
      );
    });

    test('deve copiar sem pôster quando o TMDB não tem', () async {
      series.posterPath = null;

      final copy = await source.fetchCopy(1396);

      expect(copy.posterPath, isNull);
    });

    test('deve deixar a falha do TMDB subir', () async {
      series.failure = const RateLimitFailure();

      await expectLater(
        source.fetchCopy(1396),
        throwsA(isA<RateLimitFailure>()),
      );
    });

    test('deve falhar com UnexpectedFailure sem título', () async {
      series.title = '  ';

      await expectLater(
        source.fetchCopy(1396),
        throwsA(isA<UnexpectedFailure>()),
      );
    });
  });
}
