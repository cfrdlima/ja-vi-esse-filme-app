/// Por que um comentário foi recusado, para a UI dizer o motivo.
enum CommentIssue { empty, tooLong }

/// O texto digitado não serve para um comentário (decisão 029). Sem o texto:
/// a exceção pode ir para o log.
final class InvalidCommentException implements Exception {
  const InvalidCommentException(this.issue);

  final CommentIssue issue;

  @override
  String toString() => 'InvalidCommentException: ${issue.name}';
}

/// O comentário curto da pessoa sobre um título assistido (decisão 029).
final class Comment {
  /// Tira os espaços das pontas e troca a quebra de linha, e qualquer outro
  /// caractere de controle, por um espaço: as regras do Firestore só aceitam
  /// uma linha, e quem cola um texto não precisa saber disso.
  ///
  /// Recusa com [InvalidCommentException] o vazio e o maior que [maxLength].
  factory Comment(String raw) {
    final value = _oneLine(raw);
    if (value.isEmpty) {
      throw const InvalidCommentException(CommentIssue.empty);
    }
    if (value.length > maxLength) {
      throw const InvalidCommentException(CommentIssue.tooLong);
    }
    return Comment._(value);
  }

  const Comment._(this.value);

  /// Em unidades UTF-16, que é como as regras contam o `size()`: um emoji
  /// fora do plano básico conta 2.
  static const maxLength = 200;

  // O mesmo `\p{Cc}` das regras (C0, DEL e C1), e os separadores de linha e
  // de parágrafo do Unicode, que também quebram a linha na tela.
  static final _lineBreakers = RegExp(
    r'[\u0000-\u001F\u007F-\u009F\u2028\u2029]+',
  );

  static String _oneLine(String raw) =>
      raw.replaceAll(_lineBreakers, ' ').trim();

  /// Quanto o [raw] conta para o [maxLength].
  static int lengthOf(String raw) => _oneLine(raw).length;

  final String value;

  @override
  bool operator ==(Object other) => other is Comment && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
