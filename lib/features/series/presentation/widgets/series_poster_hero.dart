import 'package:flutter/material.dart';

import '../../../../core/widgets/title_hero.dart';

/// Pôster de uma série no voo da grade até os detalhes. A tag é diferente da
/// dos filmes, porque os dois podem ter o mesmo id.
class SeriesPosterHero extends StatelessWidget {
  const SeriesPosterHero({
    required this.seriesId,
    required this.child,
    super.key,
  });

  final int seriesId;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      TitleHero(tag: 'series-poster-$seriesId', child: child);
}
