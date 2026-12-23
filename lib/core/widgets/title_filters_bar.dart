import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../explore/title_filter.dart';
import '../l10n/filter_labels.dart';
import '../media/media_kind.dart';
import '../theme/app_theme_tokens.dart';
import 'filter_chip_menu.dart';
import 'runtime_filter_chip.dart';

/// Os filtros no alto da grade de um gênero, que rolam junto com ela.
class TitleFiltersBar extends StatefulWidget {
  const TitleFiltersBar({
    required this.kind,
    required this.filter,
    required this.onChanged,
    this.leading = const [],
    this.offersNoAnimation = true,
    super.key,
  });

  /// Cada tipo tem os filtros que o TMDB aceita nele.
  final MediaKind kind;
  final TitleFilter filter;
  final ValueChanged<TitleFilter> onChanged;

  /// Os chips que dependem de uma feature, e por isso vêm da tela.
  final List<Widget> leading;

  /// Na grade da própria Animação, tirar os desenhos a deixaria vazia.
  final bool offersNoAnimation;

  @override
  State<TitleFiltersBar> createState() => _TitleFiltersBarState();
}

class _TitleFiltersBarState extends State<TitleFiltersBar> {
  // Tantos chips tomariam o lugar dos pôsteres: os menos usados esperam o toque
  // em "Mais filtros". Abertos, ficam, para não sumirem debaixo do dedo.
  bool _showsAll = false;
  final _decadeFocus = FocusNode();

  bool get _hasHiddenChoice =>
      widget.filter.decade != null ||
      widget.filter.runtime != null ||
      widget.filter.maximumAge != null ||
      widget.filter.theme != null ||
      widget.filter.studio != null ||
      widget.filter.network != null;

  @override
  void initState() {
    super.initState();
    _showsAll = _hasHiddenChoice;
  }

  @override
  void dispose() {
    _decadeFocus.dispose();
    super.dispose();
  }

  void _showAll() {
    setState(() => _showsAll = true);
    // O chip tocado sai da tela; sem isto, o foco se perderia com ele.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _decadeFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final TitleFiltersBar(
      :kind,
      :filter,
      :onChanged,
      :leading,
      :offersNoAnimation,
    ) = widget;
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    // Com o "Sem desenhos", as opções que só têm desenhos somem.
    final themes = [
      for (final theme in TitleTheme.values)
        if (!(filter.noAnimation && theme.onlyAnimation)) theme,
    ];
    final studios = [
      for (final studio in Studio.values)
        if (!(filter.noAnimation && studio.onlyAnimation)) studio,
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.sm, spacing.md, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            ...leading,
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
            if (offersNoAnimation)
              FilterChip(
                label: Text(l10n.filterNoAnimation),
                selected: filter.noAnimation,
                onSelected: (noAnimation) =>
                    onChanged(filter.withNoAnimation(noAnimation)),
              ),
            if (_showsAll) ...[
              _DecadeChip(
                filter: filter,
                onChanged: onChanged,
                focusNode: _decadeFocus,
              ),
              if (kind == MediaKind.movies) ...[
                RuntimeFilterChip(filter: filter, onChanged: onChanged),
                _AgeChip(filter: filter, onChanged: onChanged),
              ],
              FilterChipMenu<TitleTheme>(
                title: l10n.filterTheme,
                anyLabel: l10n.filterThemeAny,
                options: themes,
                selected: filter.theme,
                labelOf: (theme) => themeLabel(l10n, theme),
                onSelected: (theme) => onChanged(filter.withTheme(theme)),
              ),
              switch (kind) {
                MediaKind.movies => FilterChipMenu<Studio>(
                  title: l10n.filterStudio,
                  anyLabel: l10n.filterStudioAny,
                  options: studios,
                  selected: filter.studio,
                  labelOf: studioName,
                  onSelected: (studio) => onChanged(filter.withStudio(studio)),
                ),
                MediaKind.series => FilterChipMenu<Network>(
                  title: l10n.filterNetwork,
                  anyLabel: l10n.filterNetworkAny,
                  options: Network.values,
                  selected: filter.network,
                  labelOf: networkName,
                  onSelected: (network) =>
                      onChanged(filter.withNetwork(network)),
                ),
              },
            ] else
              ActionChip(
                avatar: const Icon(Icons.tune),
                label: Text(l10n.filterMore),
                onPressed: _showAll,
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

class _DecadeChip extends StatelessWidget {
  const _DecadeChip({
    required this.filter,
    required this.onChanged,
    required this.focusNode,
  });

  final FocusNode focusNode;

  final TitleFilter filter;
  final ValueChanged<TitleFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterChipMenu<Decade>(
      focusNode: focusNode,
      title: l10n.filterDecade,
      anyLabel: l10n.filterDecadeAny,
      options: Decade.values,
      selected: filter.decade,
      labelOf: (decade) => switch (decade.firstYear) {
        final year? => l10n.filterDecadeOf(year),
        null => l10n.filterDecadeBefore(decade.lastYear + 1),
      },
      onSelected: (decade) => onChanged(filter.withDecade(decade)),
    );
  }
}

class _AgeChip extends StatelessWidget {
  const _AgeChip({required this.filter, required this.onChanged});

  final TitleFilter filter;
  final ValueChanged<TitleFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterChipMenu<MaximumAge>(
      title: l10n.filterAge,
      anyLabel: l10n.filterAgeAny,
      options: MaximumAge.values,
      selected: filter.maximumAge,
      labelOf: (age) => l10n.filterAgeUpTo(age.years),
      onSelected: (age) => onChanged(filter.withMaximumAge(age)),
    );
  }
}
