import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../explore/title_filter.dart';
import '../theme/app_theme_tokens.dart';
import 'filter_chip_menu.dart';

/// Os filtros no alto da grade de um gênero, que rolam junto com ela.
class TitleFiltersBar extends StatelessWidget {
  const TitleFiltersBar({
    required this.filter,
    required this.onChanged,
    this.leading,
    super.key,
  });

  final TitleFilter filter;
  final ValueChanged<TitleFilter> onChanged;

  /// Um filtro que depende de uma feature, e por isso vem da tela.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.sm, spacing.md, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            ?leading,
            FilterChipMenu<OriginCountry>(
              title: l10n.filterCountry,
              anyLabel: l10n.filterCountryAny,
              options: OriginCountry.values,
              selected: filter.country,
              labelOf: (country) => _countryLabel(l10n, country),
              onSelected: (country) => onChanged(filter.withCountry(country)),
            ),
            FilterChipMenu<MinimumRating>(
              title: l10n.filterRating,
              anyLabel: l10n.filterRatingAny,
              options: MinimumRating.values,
              selected: filter.rating,
              labelOf: (rating) => l10n.filterRatingAtLeast(rating.value),
              onSelected: (rating) => onChanged(filter.withRating(rating)),
            ),
          ],
        ),
      ),
    );
  }

  static String _countryLabel(AppLocalizations l10n, OriginCountry country) =>
      switch (country) {
        OriginCountry.brazil => l10n.countryBrazil,
        OriginCountry.germany => l10n.countryGermany,
        OriginCountry.argentina => l10n.countryArgentina,
        OriginCountry.southKorea => l10n.countrySouthKorea,
        OriginCountry.spain => l10n.countrySpain,
        OriginCountry.unitedStates => l10n.countryUnitedStates,
        OriginCountry.france => l10n.countryFrance,
        OriginCountry.india => l10n.countryIndia,
        OriginCountry.italy => l10n.countryItaly,
        OriginCountry.japan => l10n.countryJapan,
        OriginCountry.mexico => l10n.countryMexico,
        OriginCountry.portugal => l10n.countryPortugal,
        OriginCountry.unitedKingdom => l10n.countryUnitedKingdom,
        OriginCountry.turkey => l10n.countryTurkey,
      };
}
