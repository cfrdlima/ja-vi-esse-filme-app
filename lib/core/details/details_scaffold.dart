import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../error/retry_wait.dart';
import '../l10n/failure_message.dart';
import '../widgets/retry_button.dart';
import '../widgets/state_fade_in.dart';
import '../widgets/state_message.dart';
import 'details_state.dart';

/// A tela de detalhes de um filme, de uma série ou de uma pessoa, com os quatro
/// estados.
class DetailsScaffold<D> extends StatefulWidget {
  const DetailsScaffold({
    required this.state,
    required this.titleOf,
    required this.untitledLabel,
    required this.notFoundMessage,
    required this.onRetry,
    required this.skeletonBuilder,
    required this.contentBuilder,
    super.key,
  });

  final DetailsState<D> state;

  /// O título da barra, vazio quando o TMDB não manda nenhum.
  final String Function(D details) titleOf;

  /// O título da barra quando o TMDB não manda nenhum.
  final String untitledLabel;
  final String notFoundMessage;
  final VoidCallback onRetry;

  /// O skeleton e o conteúdo recebem a mesma chave para o pôster. Se os
  /// detalhes chegam no meio do voo, o Hero de destino muda de pai sem sair da
  /// árvore; sem isso, o voo perde o destino e some aos poucos, com o pôster
  /// novo já parado no lugar.
  final Widget Function(Key posterKey) skeletonBuilder;
  final Widget Function(D details, Key posterKey) contentBuilder;

  @override
  State<DetailsScaffold<D>> createState() => _DetailsScaffoldState<D>();
}

class _DetailsScaffoldState<D> extends State<DetailsScaffold<D>> {
  final _posterKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(
        // Vazio até os detalhes chegarem: o título da rota anterior não serve.
        title: Text(
          switch (state) {
            DetailsLoaded(:final details)
                when widget.titleOf(details).isNotEmpty =>
              widget.titleOf(details),
            DetailsLoaded() => widget.untitledLabel,
            _ => '',
          },
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      // Do skeleton ao conteúdo não há entrada animada: o pôster passa de um
      // ao outro pela `_posterKey` sem sair do lugar, e um fade o apagaria.
      body: switch (state) {
        DetailsLoading() => widget.skeletonBuilder(_posterKey),
        // Repetir daria o mesmo resultado: a saída é o voltar da barra.
        DetailsNotFound() => StateFadeIn(
          child: StateMessage(message: widget.notFoundMessage),
        ),
        DetailsError(:final failure) => StateFadeIn(
          child: StateMessage(
            message: failureMessage(AppLocalizations.of(context), failure),
            action: RetryButton.filled(
              onPressed: widget.onRetry,
              wait: retryWaitOf(failure),
            ),
          ),
        ),
        DetailsLoaded(:final details) => widget.contentBuilder(
          details,
          _posterKey,
        ),
      },
    );
  }
}
