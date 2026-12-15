import 'package:flutter/material.dart';

import '../../../../core/widgets/title_hero.dart';

/// Pôster de um filme no voo da grade até os detalhes. A grade já tira os
/// filmes repetidos entre as páginas, e a tag fica única na aba.
class PosterHero extends StatelessWidget {
  const PosterHero({required this.movieId, required this.child, super.key});

  final int movieId;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      TitleHero(tag: 'poster-$movieId', child: child);
}
