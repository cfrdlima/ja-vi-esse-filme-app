import 'package:flutter/material.dart';

import '../../../../core/media/media_kind.dart';

/// Troca entre o sorteio de filmes e o de séries sem sair da tela, para o
/// voltar continuar levando ao Descobrir.
class TonightKinds extends StatefulWidget {
  const TonightKinds({
    required this.initialKind,
    required this.builder,
    super.key,
  });

  final MediaKind initialKind;

  /// Monta o sorteio de `kind`, já com `streamings` ligados no filtro.
  final Widget Function(
    MediaKind kind, {
    required Set<int> streamings,
    required GlobalKey selectorKey,
    required void Function(MediaKind kind, Set<int> streamings) onKindSelected,
  })
  builder;

  @override
  State<TonightKinds> createState() => _TonightKindsState();
}

class _TonightKindsState extends State<TonightKinds> {
  final _selectorKey = GlobalKey();
  late MediaKind _kind = widget.initialKind;
  Set<int> _streamings = const {};

  @override
  Widget build(BuildContext context) => widget.builder(
    _kind,
    streamings: _streamings,
    selectorKey: _selectorKey,
    onKindSelected: (kind, streamings) => setState(() {
      _kind = kind;
      _streamings = streamings;
    }),
  );
}
