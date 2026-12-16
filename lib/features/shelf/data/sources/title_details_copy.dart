import '../../../../core/details/title_details.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/title_copy.dart';

/// A cópia do título [titleId] a partir dos [details] do TMDB.
TitleCopy copyFromDetails(int titleId, TitleDetails details) {
  // Sem título, o `TitleCopy` lançaria `ArgumentError`, que é bug, e não
  // um dado ruim do TMDB.
  if (!TitleCopy.canCopy(titleId: titleId, title: details.title)) {
    throw const UnexpectedFailure('detalhes do TMDB sem título');
  }
  return TitleCopy(
    titleId: titleId,
    title: details.title,
    posterPath: details.posterPath,
  );
}
