import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../network/tmdb_image_url.dart';
import '../theme/app_motion.dart';
import '../theme/app_sizes.dart';
import '../theme/app_theme_tokens.dart';
import '../widgets/section_title.dart';
import 'watch_options.dart';

/// Onde assistir ao título no Brasil, com o crédito ao JustWatch que o TMDB
/// exige (override `detalhes.md`, seção "Onde assistir").
class WatchSection extends StatelessWidget {
  const WatchSection({required this.options, super.key});

  final WatchOptions options;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final groups = [
      (l10n.watchSubscription, options.subscription),
      (l10n.watchFree, options.free),
      (l10n.watchRentOrBuy, options.rentOrBuy),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.sm,
      children: [
        SectionTitle(text: l10n.detailsWatchTitle),
        for (final (label, providers) in groups)
          if (providers.isNotEmpty)
            Padding(
              // Com o `spacing` da coluna, separa os grupos mais que as linhas
              // de serviços dentro de cada um.
              padding: EdgeInsets.only(bottom: spacing.sm),
              child: _ProviderGroup(label: label, providers: providers),
            ),
        Text(
          l10n.watchSource,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Um grupo de serviços, que o leitor de tela lê num nó só.
class _ProviderGroup extends StatelessWidget {
  const _ProviderGroup({required this.label, required this.providers});

  final String label;
  final List<WatchProvider> providers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).watchGroupSemantics(
        label,
        providers.map((provider) => provider.name).join(', '),
      ),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.xs,
        children: [
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Wrap(
            spacing: spacing.md,
            runSpacing: spacing.sm,
            children: [
              for (final provider in providers)
                _ProviderLabel(provider: provider),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProviderLabel extends StatelessWidget {
  const _ProviderLabel({required this.provider});

  final WatchProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppThemeTokens>()!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(tokens.radii.sm),
          child: SizedBox.square(
            dimension: AppSizes.providerLogo,
            child: _ProviderLogo(path: provider.logoPath),
          ),
        ),
        SizedBox(width: tokens.spacing.sm),
        Flexible(child: Text(provider.name, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}

class _ProviderLogo extends StatelessWidget {
  const _ProviderLogo({required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    if (path == null) return const _LogoPlaceholder();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return CachedNetworkImage(
      imageUrl: TmdbImageUrl.providerLogo(path).toString(),
      fit: BoxFit.cover,
      fadeInDuration: reduceMotion ? Duration.zero : AppMotion.medium,
      fadeOutDuration: reduceMotion ? Duration.zero : AppMotion.short,
      placeholder: (_, _) => const _LogoPlaceholder(),
      errorWidget: (_, _, _) => const _LogoPlaceholder(),
    );
  }
}

class _LogoPlaceholder extends StatelessWidget {
  const _LogoPlaceholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(child: Icon(Icons.live_tv, color: colors.onSurfaceVariant)),
    );
  }
}
