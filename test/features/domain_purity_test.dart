import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `domain/` é Dart puro (CLAUDE.md): só a biblioteca básica do Dart, outros
/// arquivos de `domain/` e os de `core/` em `allowedCoreFiles`, que também são
/// conferidos aqui.
///
/// O teste é transversal a todas as features, por isso não espelha nenhum
/// arquivo de `lib/`.
void main() {
  const allowedDartLibraries = {
    'dart:core',
    'dart:async',
    'dart:collection',
    'dart:math',
  };
  const allowedCoreFiles = {
    'core/details/age_rating.dart',
    'core/details/cast_member.dart',
    'core/details/recommended_titles.dart',
    'core/details/title_details.dart',
    'core/details/trailer.dart',
    'core/details/watch_options.dart',
    'core/error/failures.dart',
    'core/explore/title_filter.dart',
    'core/paging/paged_result.dart',
    'core/search/search_query.dart',
  };
  const packagePrefix = 'package:ja_vi_esse_filme/';

  final libDir = Directory('lib').absolute.uri;

  // A diretiva inteira, mesmo quebrada em várias linhas, até o `;`.
  final directive = RegExp(
    r'^\s*(?:import|export)\b(.*?);',
    multiLine: true,
    dotAll: true,
  );
  // Todas as URIs da diretiva, incluindo as de import condicional
  // (`if (dart.library.io) '...'`) e as raw strings.
  final uriLiteral = RegExp(r'''r?(['"])(.*?)\1''');

  List<File> domainFiles() => Directory('lib/features')
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) =>
            f.uri.pathSegments.contains('domain') && f.path.endsWith('.dart'),
      )
      .toList();

  Iterable<String> urisOf(File file) => directive
      .allMatches(file.readAsStringSync())
      .expand((d) => uriLiteral.allMatches(d.group(1)!))
      .map((m) => m.group(2)!);

  bool isInsideAllowedLib(Uri target) {
    if (!target.path.startsWith(libDir.path)) return false;
    final segments = Uri(
      path: target.path.substring(libDir.path.length),
    ).pathSegments;
    final isDomain =
        segments.length > 2 &&
        segments.first == 'features' &&
        segments.contains('domain');
    return isDomain || allowedCoreFiles.contains(segments.join('/'));
  }

  bool isAllowed(File file, String uri) {
    if (uri.startsWith('dart:')) return allowedDartLibraries.contains(uri);
    if (uri.startsWith(packagePrefix)) {
      return isInsideAllowedLib(
        libDir.resolve(uri.substring(packagePrefix.length)),
      );
    }
    if (Uri.parse(uri).hasScheme) return false;
    return isInsideAllowedLib(file.absolute.uri.resolve(uri));
  }

  test('deve encontrar arquivos de domain para verificar', () {
    expect(domainFiles(), isNotEmpty);
  });

  test('nenhum domain importa nada fora do Dart puro e do próprio domain', () {
    final violations = [
      for (final file in domainFiles())
        for (final uri in urisOf(file))
          if (!isAllowed(file, uri)) '${file.path}: $uri',
    ];

    expect(violations, isEmpty);
  });

  test('os arquivos de core aceitos pelo domain também são Dart puro', () {
    final violations = [
      for (final path in allowedCoreFiles)
        for (final uri in urisOf(File('lib/$path')))
          if (!isAllowed(File('lib/$path'), uri)) '$path: $uri',
    ];

    expect(violations, isEmpty);
  });
}
