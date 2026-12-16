/// Uma pessoa achada na busca: o bastante para reconhecê-la e abri-la.
final class PersonSummary {
  const PersonSummary({required this.id, required this.name, this.photoPath});

  final int id;
  final String name;

  /// Caminho da foto no TMDB, ou `null` quando não há foto.
  final String? photoPath;
}
