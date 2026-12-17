import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../network/tmdb_image_url.dart';
import '../theme/app_sizes.dart';
import '../theme/app_theme_tokens.dart';
import 'card_button.dart';
import 'cast_member.dart';
import 'person_photo.dart';
import 'text_scaled_width.dart';

/// Uma pessoa do elenco: foto 2:3, nome e personagem, num botão só. A foto é
/// decorativa dentro dele.
class CastMemberCard extends StatelessWidget {
  const CastMemberCard({required this.member, required this.onTap, super.key});

  final CastMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final character = member.character;
    final width = textScaledWidth(context, AppSizes.castPhotoWidth);
    return CardButton(
      label: character.isEmpty
          ? member.name
          : AppLocalizations.of(
              context,
            ).castMemberSemantics(member.name, character),
      width: width,
      onTap: onTap,
      children: [
        PersonPhoto(
          url: switch (member.profilePath) {
            final path? => TmdbImageUrl.profile(path),
            null => null,
          },
          width: width,
        ),
        SizedBox(height: spacing.xs),
        Text(
          member.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
        // Uma linha só: o cartão mais alto dita a altura da fileira, e um
        // personagem em duas abriria um vão embaixo dos outros. O leitor de
        // tela lê o personagem inteiro pelo rótulo do cartão.
        if (character.isNotEmpty)
          Text(
            character,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
