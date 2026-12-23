import 'package:flutter/material.dart';

import '../../../../core/explore/title_filter.dart';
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

  /// Monta o sorteio de `kind`, já com `shared` ligado no filtro.
  final Widget Function(
    MediaKind kind, {
    required TitleFilter shared,
    required GlobalKey selectorKey,
    required void Function(MediaKind kind, TitleFilter shared) onKindSelected,
  })
  builder;

  @override
  State<TonightKinds> createState() => _TonightKindsState();
}

class _TonightKindsState extends State<TonightKinds> {
  final _selectorKey = GlobalKey();
  late MediaKind _kind = widget.initialKind;
  TitleFilter _shared = const TitleFilter();

  @override
  Widget build(BuildContext context) => widget.builder(
    _kind,
    shared: _shared,
    selectorKey: _selectorKey,
    onKindSelected: (kind, shared) => setState(() {
      _kind = kind;
      _shared = shared;
    }),
  );
}
