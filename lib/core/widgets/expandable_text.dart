import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Texto longo recolhido, com "Ler mais" e "Ler menos". O texto que cabe
/// recolhido aparece sem botão.
class ExpandableText extends StatefulWidget {
  const ExpandableText({required this.text, super.key});

  final String text;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText>
    with AutomaticKeepAliveClientMixin {
  static const _collapsedLines = 5;

  var _expanded = false;

  // Numa lista preguiçosa, o texto aberto não pode se recolher ao sair da tela.
  @override
  bool get wantKeepAlive => _expanded;

  void _toggle() {
    setState(() => _expanded = !_expanded);
    updateKeepAlive();
  }

  bool _overflows(BuildContext context, TextStyle? style, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.text,
        // O `Text` engrossa a letra sozinho com o "texto em negrito" do
        // Android; medida sem isso, o texto seria cortado sem botão.
        style: MediaQuery.boldTextOf(context)
            ? (style ?? const TextStyle()).copyWith(fontWeight: FontWeight.bold)
            : style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: _collapsedLines,
    )..layout(maxWidth: maxWidth);
    final overflows = painter.didExceedMaxLines;
    painter.dispose();
    return overflows;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    // O estilo com que o `Text` desenha, para a medida bater com a tela.
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(Theme.of(context).textTheme.bodyLarge);
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.text,
            style: style,
            maxLines: _expanded ? null : _collapsedLines,
            overflow: _expanded ? null : TextOverflow.ellipsis,
          ),
          if (_overflows(context, style, constraints.maxWidth))
            TextButton(
              onPressed: _toggle,
              child: Text(_expanded ? l10n.readLess : l10n.readMore),
            ),
        ],
      ),
    );
  }
}
