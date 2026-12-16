import '../error/failures.dart';
import '../paging/paged_result.dart';

/// Lê uma lista paginada do TMDB (`page`, `total_pages` e `results`).
/// Os itens seguem as regras do [parseTmdbItems].
PagedResult<T> parseTmdbPage<T>(
  Map<String, Object?> json,
  T Function(Map<String, Object?> item) parseItem,
) {
  final page = json['page'];
  final totalPages = json['total_pages'];
  if (page is! int || totalPages is! int) {
    throw const UnexpectedFailure('página do TMDB sem page/total_pages');
  }
  return PagedResult(
    items: parseTmdbItems(json['results'], parseItem),
    page: page,
    totalPages: totalPages,
  );
}

/// Lê os itens de um `results` do TMDB.
///
/// [parseItem] lança [FormatException] no item que não serve. Um item
/// quebrado não derruba a lista inteira: ele só some dela. O item adulto
/// também some.
List<T> parseTmdbItems<T>(
  Object? results,
  T Function(Map<String, Object?> item) parseItem,
) => [
  if (results is List<Object?>)
    for (final item in results) ...?_tryParse(item, parseItem),
];

List<T>? _tryParse<T>(
  Object? item,
  T Function(Map<String, Object?> item) parseItem,
) {
  if (item is! Map<String, Object?>) return null;
  // O app é para 13+ (política de privacidade, seção 11), e nem toda lista do
  // TMDB aceita o `include_adult=false` (ex.: as em alta).
  if (item['adult'] == true) return null;
  try {
    return [parseItem(item)];
  } on FormatException {
    return null;
  }
}
