import 'package:flutter/material.dart';

import '../../../../core/widgets/title_poster.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie.dart';

/// Pôster 2:3 de um filme. Sem `posterPath`, enquanto carrega ou se a imagem
/// falhar, mostra um placeholder desenhado. Com [onTap], vira um botão do
/// tamanho do pôster.
class MoviePoster extends StatelessWidget {
  /// Pôster da grade, lido pelo título do filme.
  MoviePoster({required Movie movie, this.onTap, super.key})
    : posterPath = movie.posterPath,
      label = movie.title;

  /// Pôster lido pelo [label], como o "Pôster de…" do cabeçalho dos Detalhes,
  /// que não tem um `Movie` em mãos.
  const MoviePoster.labeled({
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
    label: label.isEmpty ? AppLocalizations.of(context).movieUntitled : label,
    placeholderIcon: Icons.movie_outlined,
    onTap: onTap,
  );
}
