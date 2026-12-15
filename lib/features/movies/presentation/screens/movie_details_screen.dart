import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/retry_wait.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie.dart';
import '../state/movie_details_notifier.dart';
import '../state/movie_details_state.dart';
import '../widgets/movie_details_content.dart';
import '../widgets/movie_details_skeleton.dart';

/// Detalhes de um filme, numa rota dentro da aba que o abriu.
class MovieDetailsScreen extends StatefulWidget {
  const MovieDetailsScreen({this.preview, super.key});

  /// O filme tocado na grade, para o pôster aparecer antes dos detalhes.
  final Movie? preview;

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  // O pôster passa do skeleton para o conteúdo sem perder o Hero.
  final _posterKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<MovieDetailsNotifier>();
    final l10n = AppLocalizations.of(context);
    final state = notifier.state;
    return Scaffold(
      appBar: AppBar(
        // Vazio até o filme chegar: o título da rota anterior não serve.
        title: Text(
          switch (state) {
            MovieDetailsLoaded(:final details) when details.title.isNotEmpty =>
              details.title,
            MovieDetailsLoaded() => l10n.movieUntitled,
            _ => '',
          },
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: switch (state) {
        MovieDetailsLoading() => MovieDetailsSkeleton(
          preview: widget.preview,
          posterKey: _posterKey,
        ),
        // Repetir daria o mesmo resultado: a saída é o voltar da barra.
        MovieDetailsNotFound() => StateMessage(message: l10n.movieNotFound),
        MovieDetailsError(:final failure) => StateMessage(
          message: failureMessage(l10n, failure),
          action: RetryButton.filled(
            onPressed: notifier.load,
            wait: retryWaitOf(failure),
          ),
        ),
        MovieDetailsLoaded(:final details) => MovieDetailsContent(
          details: details,
          posterKey: _posterKey,
        ),
      },
    );
  }
}
