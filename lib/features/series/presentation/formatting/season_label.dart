import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/season.dart';

/// O nome da temporada como aparece na tela, nunca vazio.
String seasonLabel(
  AppLocalizations l10n, {
  required int number,
  required String name,
}) {
  if (name.isNotEmpty) return name;
  return number == SeasonSummary.specialsNumber
      ? l10n.seasonSpecials
      : l10n.seasonName(number);
}
