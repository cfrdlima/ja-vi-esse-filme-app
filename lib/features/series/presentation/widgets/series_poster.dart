import 'package:flutter/material.dart';

import '../../../../core/widgets/title_poster.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/series.dart';

/// Pôster de uma série. Com [onTap], vira um botão do tamanho do pôster.
class SeriesPoster extends StatelessWidget {
  /// Pôster da grade, lido pelo nome da série.
  SeriesPoster({required Series series, this.onTap, super.key})
    : posterPath = series.posterPath,
      label = series.name;

  /// Pôster lido pelo [label], como o "Pôster de…" do cabeçalho dos Detalhes.
  const SeriesPoster.labeled({
    required this.posterPath,
    required this.label,
    super.key,
  }) : onTap = null;

  final String? posterPath;

  /// O que o leitor de tela lê; vazio vira "sem título".
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => TitlePoster(
    posterPath: posterPath,
    label: label.isEmpty ? AppLocalizations.of(context).seriesUntitled : label,
    placeholderIcon: Icons.tv_outlined,
    onTap: onTap,
  );
}
