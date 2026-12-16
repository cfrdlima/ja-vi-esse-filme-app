import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/network/tmdb_image_url.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../people/domain/entities/person_summary.dart';

/// As pessoas com o nome buscado, numa faixa que rola para o lado acima dos
/// títulos (override `buscar.md`).
class PeopleStrip extends StatelessWidget {
  const PeopleStrip({required this.people, required this.onTap, super.key});

  final List<PersonSummary> people;
  final ValueChanged<PersonSummary> onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.md,
            spacing.md,
            spacing.md,
            spacing.sm,
          ),
          child: SectionTitle(
            text: AppLocalizations.of(context).searchPeopleTitle,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          child: Row(
            spacing: spacing.sm,
            children: [
              for (final person in people)
                ActionChip(
                  key: ValueKey(person.id),
                  avatar: _Avatar(path: person.photoPath),
                  label: Text(person.name),
                  onPressed: () => onTap(person),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) => switch (path) {
    final path? => CircleAvatar(
      backgroundImage: CachedNetworkImageProvider(
        TmdbImageUrl.profile(path).toString(),
      ),
      // A foto que falha deixa só o círculo: o nome está ao lado.
      onBackgroundImageError: (_, _) {},
    ),
    null => const Icon(Icons.person),
  };
}
