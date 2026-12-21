import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/comment.dart';

void main() {
  Matcher throwsIssue(CommentIssue issue) => throwsA(
    isA<InvalidCommentException>().having((e) => e.issue, 'issue', issue),
  );

  test('deve tirar os espaços das pontas', () {
    expect(Comment('  Chorei no fim. ').value, 'Chorei no fim.');
  });

  for (final (label, raw) in [
    ('a quebra de linha', 'Muito\nbom'),
    ('a linha em branco', 'Muito\r\n\r\nbom'),
    ('o tab', 'Muito\tbom'),
    ('o caractere nulo', 'Muito\u0000bom'),
    ('o controle C1', 'Muito\u0085bom'),
    ('o separador de linha', 'Muito\u2028bom'),
    ('o separador de parágrafo', 'Muito\u2029bom'),
  ]) {
    test('deve trocar $label por um espaço', () {
      expect(Comment(raw).value, 'Muito bom');
    });
  }

  for (final raw in ['', '   ', '\n\t']) {
    test('deve recusar o vazio ${raw.codeUnits}', () {
      expect(() => Comment(raw), throwsIssue(CommentIssue.empty));
    });
  }

  test('deve aceitar 200 caracteres, sem contar as pontas', () {
    expect(Comment(' ${'a' * 200} ').value, 'a' * 200);
  });

  test('deve recusar mais de 200 caracteres', () {
    expect(() => Comment('a' * 201), throwsIssue(CommentIssue.tooLong));
  });

  // As regras do Firestore contam unidades UTF-16.
  test('deve contar o emoji como dois', () {
    expect(() => Comment('😀' * 101), throwsIssue(CommentIssue.tooLong));
  });

  test('deve ser igual a outro com o mesmo texto', () {
    expect(Comment('Bom'), Comment(' Bom'));
  });

  test('a exceção não deve levar o texto', () {
    expect(
      const InvalidCommentException(CommentIssue.tooLong).toString(),
      'InvalidCommentException: tooLong',
    );
  });
}
