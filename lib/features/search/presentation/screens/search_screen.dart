import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/search/search_query.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/media_kind_selector.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../movies/presentation/widgets/paged_movies_view.dart';
import '../../../series/presentation/widgets/paged_series_view.dart';
import '../state/search_notifier.dart';

/// Aba Buscar: o seletor "Filmes | Séries", o campo de busca e a grade do
/// termo digitado, com paginação infinita.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  /// O máximo da altura para o seletor e o campo. Só pesa num celular pequeno
  /// com fonte grande e teclado aberto: aí eles rolam em vez de vazar, e o
  /// campo com foco fica à vista.
  static const _maxHeaderFraction = 2 / 3;

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchNotifier>();
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.searchTitle)),
      body: LayoutBuilder(
        builder: (_, constraints) => Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * _maxHeaderFraction,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    MediaKindSelector(
                      selected: search.kind,
                      onSelected: search.select,
                    ),
                    _SearchField(
                      label: switch (search.kind) {
                        MediaKind.movies => l10n.searchFieldLabel,
                        MediaKind.series => l10n.searchSeriesFieldLabel,
                      },
                      onChanged: search.onQueryChanged,
                      onSubmitted: search.submit,
                      onCleared: search.clear,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: _SearchBody(state: search.state)),
          ],
        ),
      ),
    );
  }
}

/// Campo com rótulo visível (`ui-ux-pro-max`, "Input Labels") e botão de
/// limpar quando há texto.
class _SearchField extends StatefulWidget {
  const _SearchField({
    required this.label,
    required this.onChanged,
    required this.onSubmitted,
    required this.onCleared,
  });

  final String label;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCleared;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  void _clear() {
    _controller.clear();
    widget.onCleared();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.sm, spacing.md, 0),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        // Corta na mesma unidade do domínio. O `maxLength` contaria
        // caracteres visíveis, e um acento combinante passaria do limite.
        inputFormatters: const [_CodePointLimit(SearchQuery.maxLength)],
        textInputAction: TextInputAction.search,
        // O app não guarda o que é buscado (política, seção 3.1), e pede o
        // mesmo ao teclado. Sugestão e correção continuam ajudando a digitar.
        enableIMEPersonalizedLearning: false,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: ListenableBuilder(
            listenable: _controller,
            builder: (_, _) => _controller.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: l10n.searchClear,
                    icon: const Icon(Icons.close),
                    onPressed: _clear,
                  ),
          ),
        ),
      ),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody({required this.state});

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      SearchIdle() => const _IdleView(),
      SearchTooLong() => StateMessage(
        message: l10n.searchTooLong(SearchQuery.maxLength),
      ),
      SearchWaiting() => StateMessage(message: l10n.searchWaiting),
      SeriesSearchActive(:final results) => ListenableBuilder(
        listenable: results,
        builder: (_, _) => PagedSeriesView(
          key: ObjectKey(results),
          notifier: results,
          onSeriesTap: (series) => context.go(
            AppRoutes.seriesDetails(AppRoutes.search, series.id),
            extra: series,
          ),
          empty: StateMessage(
            message: l10n.searchSeriesEmpty(results.query.text),
          ),
        ),
      ),
      MovieSearchActive(:final results) => ListenableBuilder(
        listenable: results,
        builder: (_, _) => PagedMoviesView(
          // Um termo novo é uma grade nova, que começa do topo.
          key: ObjectKey(results),
          notifier: results,
          onMovieTap: (movie) => context.go(
            AppRoutes.movieDetails(AppRoutes.search, movie.id),
            extra: movie,
          ),
          // Repetir a mesma busca daria o mesmo vazio: a ação é mudar o termo.
          empty: StateMessage(message: l10n.searchEmpty(results.query.text)),
        ),
      ),
    };
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    // Rolável para a fonte grande não vazar com o teclado aberto.
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search,
              size: AppSizes.stateIcon,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: spacing.md),
            Text(
              AppLocalizations.of(context).searchIdle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Limita o texto a [max] code points, cortando o que passar (como no colar).
class _CodePointLimit extends TextInputFormatter {
  const _CodePointLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final runes = newValue.text.runes;
    if (runes.length <= max) return newValue;
    final text = String.fromCharCodes(runes.take(max));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
