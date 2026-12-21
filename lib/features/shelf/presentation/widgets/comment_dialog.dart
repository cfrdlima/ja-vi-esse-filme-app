import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/comment.dart';

/// A resposta do [CommentDialog]: o comentário novo, ou nulo para apagar.
typedef CommentAnswer = ({Comment? comment});

/// O comentário da pessoa sobre o que assistiu, para escrever, editar ou
/// apagar (decisão 029, override `detalhes.md`). Fecha sem resposta no
/// "Cancelar" e no voltar.
class CommentDialog extends StatefulWidget {
  const CommentDialog({this.initial, super.key});

  /// O comentário atual, ou o que o servidor recusou; nulo ao escrever o
  /// primeiro.
  final Comment? initial;

  static Future<CommentAnswer?> show(
    BuildContext context, {
    Comment? initial,
  }) => showDialog<CommentAnswer>(
    context: context,
    // Um toque fora sem querer jogaria o texto fora.
    barrierDismissible: false,
    builder: (_) => CommentDialog(initial: initial),
  );

  @override
  State<CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<CommentDialog> {
  late final _controller = TextEditingController(
    text: widget.initial?.value ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// O comentário válido, ou o motivo da recusa.
  (Comment?, CommentIssue?) _parse() {
    try {
      return (Comment(_controller.text), null);
    } on InvalidCommentException catch (e) {
      return (null, e.issue);
    }
  }

  void _submit() {
    if (_parse() case (final Comment comment, _)) _answer(comment);
  }

  void _answer(Comment? comment) =>
      Navigator.of(context).pop<CommentAnswer>((comment: comment));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (comment, issue) = _parse();
    final editing = widget.initial != null;
    return AlertDialog(
      title: Text(editing ? l10n.commentEdit : l10n.commentWrite),
      // Com fonte grande, o campo rola dentro do diálogo.
      content: SingleChildScrollView(
        child: TextField(
          controller: _controller,
          autofocus: true,
          // Cresce com o texto, mas o Enter salva: é uma linha só.
          maxLines: null,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: l10n.commentLabel,
            helperText: l10n.commentHelp,
            helperMaxLines: 3,
            // Conta como as regras do Firestore, em unidades UTF-16, e não
            // em grafemas como o `maxLength`.
            counterText: l10n.commentCounter(
              Comment.lengthOf(_controller.text),
              Comment.maxLength,
            ),
            // O vazio só desabilita o "Salvar": não é erro de ninguém.
            errorText: issue == CommentIssue.tooLong
                ? l10n.commentTooLong(Comment.maxLength)
                : null,
            errorMaxLines: 3,
          ),
        ),
      ),
      actions: [
        if (editing)
          TextButton(
            onPressed: () => _answer(null),
            child: Text(l10n.commentDelete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commentCancel),
        ),
        TextButton(
          onPressed: comment == null ? null : _submit,
          child: Text(l10n.commentSave),
        ),
      ],
    );
  }
}
