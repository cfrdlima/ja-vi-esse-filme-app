import 'dart:async';

import 'package:ja_vi_esse_filme/core/links/external_link_opener.dart';

/// Guarda as URLs pedidas e, com [failure], falha como o abridor de verdade.
/// Com [pending], cada `open` só termina quando o teste completar o
/// completer, como o app externo que demora a abrir.
final class FakeLinkOpener implements ExternalLinkOpener {
  FakeLinkOpener({this.failure, this.pending});

  final LinkNotOpened? failure;
  final Completer<void>? pending;
  final opened = <Uri>[];

  @override
  Future<void> open(Uri url) async {
    opened.add(url);
    if (pending case final pending?) await pending.future;
    if (failure case final failure?) throw failure;
  }
}
