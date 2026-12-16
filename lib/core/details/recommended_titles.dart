/// Teto dos recomendados mostrados nos Detalhes, na ordem do TMDB.
const maxRecommendedTitles = 15;

/// O que os Detalhes mostram em "Recomendados": as [recommendations] ou, sem
/// nenhuma, os [similar] (decisão 027).
///
/// O título aberto ([ownId]) e os repetidos saem antes da escolha, para uma
/// lista só com eles também dar lugar à reserva.
List<T> recommendedTitles<T>({
  required int ownId,
  required Iterable<T> recommendations,
  required Iterable<T> similar,
  required int Function(T title) idOf,
}) {
  List<T> others(Iterable<T> titles) {
    final seen = {ownId};
    return List.unmodifiable(
      titles.where((title) => seen.add(idOf(title))).take(maxRecommendedTitles),
    );
  }

  final recommended = others(recommendations);
  return recommended.isNotEmpty ? recommended : others(similar);
}
