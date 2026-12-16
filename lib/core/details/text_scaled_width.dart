import 'package:flutter/material.dart';

/// A largura [base] de um cartão com texto `bodyMedium`, crescida na escala
/// desse texto: com a largura fixa, o nome quebrava no meio da palavra na
/// fonte grande. A escala do Android é não linear, por isso o fator vem do
/// tamanho da fonte do nome, e não da [base].
double textScaledWidth(BuildContext context, double base) {
  final fontSize = Theme.of(context).textTheme.bodyMedium!.fontSize!;
  return base * MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
}
