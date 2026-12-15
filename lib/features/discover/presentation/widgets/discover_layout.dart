import 'package:flutter/material.dart';

/// Seletor e chips ([header]) sobre a grade. Num celular em pé eles ficam
/// presos no topo. Com pouca altura para o tamanho da fonte (celular deitado,
/// fonte grande), rolam junto com a grade, que senão sumiria.
class DiscoverLayout extends StatefulWidget {
  const DiscoverLayout({
    required this.header,
    required this.gridBuilder,
    super.key,
  });

  final Widget header;

  /// Monta a grade. O `scrollingHeader` é o [header] quando ele rola junto, e
  /// nulo quando já está preso no topo.
  final Widget Function(Widget? scrollingHeader) gridBuilder;

  /// O que o [header] ocupa com a fonte normal; cresce com ela.
  static const _headerHeight = 140.0;

  /// O mínimo de grade para o [header] ficar preso: pouco mais de uma fileira
  /// de pôsteres.
  static const _minGridHeight = 240.0;

  static double _minFixedHeight(BuildContext context) {
    // O Android amplia menos os tamanhos grandes, então a escala é medida
    // numa letra do tamanho do rótulo, e não na altura inteira.
    final labelSize = Theme.of(context).textTheme.titleMedium!.fontSize!;
    final fontScale =
        MediaQuery.textScalerOf(context).scale(labelSize) / labelSize;
    return _minGridHeight + _headerHeight * fontScale;
  }

  @override
  State<DiscoverLayout> createState() => _DiscoverLayoutState();
}

class _DiscoverLayoutState extends State<DiscoverLayout> {
  // O mesmo cabeçalho muda de lugar na árvore quando o celular gira ou a
  // lista troca de estado; com a chave, ele não perde o foco nem a animação.
  final _headerKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final minHeight = DiscoverLayout._minFixedHeight(context);
    final header = KeyedSubtree(key: _headerKey, child: widget.header);
    return LayoutBuilder(
      builder: (_, constraints) => constraints.maxHeight < minHeight
          ? widget.gridBuilder(header)
          : Column(
              children: [
                header,
                Expanded(child: widget.gridBuilder(null)),
              ],
            ),
    );
  }
}
