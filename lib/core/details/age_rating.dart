/// Classificação indicativa do Brasil, da mais livre à mais restritiva. A
/// ordem dos valores é a da restrição.
enum AgeRating {
  everyone(0),
  from6(6),
  from10(10),
  from12(12),
  from14(14),
  from16(16),
  from18(18);

  const AgeRating(this.minimumAge);

  /// Zero no Livre.
  final int minimumAge;
}
