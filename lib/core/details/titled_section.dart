import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';
import '../widgets/section_title.dart';

/// Uma seção dos Detalhes que pode sumir sozinha. O respiro de cima vem junto
/// com ela, para não sobrar quando ela some.
class TitledSection extends StatelessWidget {
  const TitledSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Padding(
      padding: EdgeInsets.only(top: spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(text: title),
          SizedBox(height: spacing.sm),
          child,
        ],
      ),
    );
  }
}
