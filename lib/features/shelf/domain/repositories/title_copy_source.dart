import '../entities/title_copy.dart';

/// De onde vem a cópia atual de um filme ou de uma série (o TMDB), para
/// renovar a cópia vencida da Estante (decisão 013).
abstract interface class TitleCopySource {
  /// Pode falhar com as falhas de `core/error/failures.dart`: título que
  /// sumiu do TMDB é `NotFoundFailure`.
  Future<TitleCopy> fetchCopy(int titleId);
}
