import 'package:flutter/material.dart';

/// Pôster que voa da grade até os detalhes. A [tag] só precisa ser única no
/// navigator da aba. Com o movimento reduzido, não há voo: a troca é a da
/// rota.
class TitleHero extends StatelessWidget {
  const TitleHero({required this.tag, required this.child, super.key});

  final String tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return Hero(tag: tag, child: child);
  }
}
