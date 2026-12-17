import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../links/external_link_opener.dart';

/// Item de lista que abre [url] fora do app pelo [ExternalLinkOpener], e
/// avisa com [failureMessage] quando nenhum app abre o link.
class ExternalLinkTile extends StatefulWidget {
  const ExternalLinkTile({
    required this.url,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.semanticsLabel,
    required this.failureMessage,
    super.key,
  });

  final Uri url;
  final IconData icon;
  final String title;
  final String subtitle;

  /// Diz para onde o link leva, porque o leitor de tela não vê o ícone.
  final String semanticsLabel;
  final String failureMessage;

  @override
  State<ExternalLinkTile> createState() => _ExternalLinkTileState();
}

class _ExternalLinkTileState extends State<ExternalLinkTile> {
  /// Trava o toque enquanto o app externo abre: o segundo toque de quem toca
  /// duas vezes abriria o link de novo por cima.
  bool _opening = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void open() => _open(context);
    // Um nó só, de link e não de botão: o rótulo já diz que o link sai do
    // app. Por isso o toque fica também no `Semantics`.
    return Semantics(
      link: true,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      onTap: open,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(widget.icon),
        title: Text(
          widget.title,
          style: theme.textTheme.bodyLarge,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          widget.subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.open_in_new),
        onTap: open,
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    if (_opening) return;
    _opening = true;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ExternalLinkOpener>().open(widget.url);
    } on LinkNotOpened {
      messenger.showSnackBar(SnackBar(content: Text(widget.failureMessage)));
    } finally {
      _opening = false;
    }
  }
}
