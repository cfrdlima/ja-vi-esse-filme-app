import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/media/media_kind.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/search/search_query.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/media_kind_selector.dart';
import '../../../../core/widgets/state_fade_in.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../movies/domain/entities/movie_genre.dart';
import '../../../movies/presentation/formatting/movie_genre_label.dart';
import '../../../movies/presentation/widgets/paged_movies_view.dart';
import '../../../people/domain/entities/person_summary.dart';
import '../../../series/domain/entities/series_genre.dart';
import '../../../series/presentation/formatting/series_genre_label.dart';
import '../../../series/presentation/widgets/paged_series_view.dart';
import '../state/search_notifier.dart';
import '../widgets/genre_chips.dart';
import '../widgets/people_strip.dart';
import '../widgets/trending_people.dart';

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
    // Fora do LayoutBuilder, que roda a cada quadro da animação do teclado.
    final header = SingleChildScrollView(
      child: Column(
        children: [
          MediaKindSelector(selected: search.kind, onSelected: search.select),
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
    );
    final body = Expanded(
      child: _SearchBody(kind: search.kind, state: search.state),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.searchTitle),
        // O seletor e o campo ficam entre ela e a rolagem: só a barra mudaria
        // de cor.
        notificationPredicate: (_) => false,
      ),
      body: LayoutBuilder(
        builder: (_, constraints) => Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * _maxHeaderFraction,
              ),
              child: header,
            ),
            body,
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
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.md, spacing.md, 0),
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
  const _SearchBody({required this.kind, required this.state});

  final MediaKind kind;
  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      SearchIdle() => StateFadeIn(
        key: const ValueKey('idle'),
        child: _IdleView(kind: kind),
      ),
      SearchTooLong() => StateFadeIn(
        key: const ValueKey('tooLong'),
        child: StateMessage(message: l10n.searchTooLong(SearchQuery.maxLength)),
      ),
      SearchWaiting() => StateFadeIn(
        key: const ValueKey('waiting'),
        child: StateMessage(message: l10n.searchWaiting),
      ),
      SeriesSearchActive(:final results) => ListenableBuilder(
        listenable: results,
        builder: (_, _) => PagedSeriesView(
          key: ObjectKey(results),
          notifier: results,
          header: _peopleStrip(context, results.people),
          onSeriesTap: (series) => context.go(
            AppRoutes.seriesDetails(AppRoutes.search, series.id),
            extra: series,
          ),
          empty: StateMessage(
            message: results.people.isEmpty
                ? l10n.searchSeriesEmpty(results.query.text)
                : l10n.searchOnlyPeople,
          ),
        ),
      ),
      MovieSearchActive(:final results) => ListenableBuilder(
        listenable: results,
        builder: (_, _) => PagedMoviesView(
          // Um termo novo é uma grade nova, que começa do topo.
          key: ObjectKey(results),
          notifier: results,
          header: _peopleStrip(context, results.people),
          onMovieTap: (movie) => context.go(
            AppRoutes.movieDetails(AppRoutes.search, movie.id),
            extra: movie,
          ),
          // Repetir a mesma busca daria o mesmo vazio: a ação é mudar o termo.
          empty: StateMessage(
            message: results.people.isEmpty
                ? l10n.searchEmpty(results.query.text)
                : l10n.searchOnlyPeople,
          ),
        ),
      ),
    };
  }
}

Widget? _peopleStrip(BuildContext context, List<PersonSummary> people) =>
    people.isEmpty
    ? null
    : PeopleStrip(
        title: AppLocalizations.of(context).searchPeopleTitle,
        people: people,
        onTap: (person) =>
            context.go(AppRoutes.person(AppRoutes.search, person.id)),
      );

/// O convite a buscar e os gêneros do lado escolhido no seletor.
class _IdleView extends StatelessWidget {
  const _IdleView({required this.kind});

  final MediaKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: spacing.md),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.searchIdle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: spacing.lg),
                switch (kind) {
                  MediaKind.movies => GenreChips(
                    genres: MovieGenre.values,
                    labelOf: (genre) => movieGenreLabel(l10n, genre),
                    onSelected: (genre) =>
                        context.go(AppRoutes.movieGenre(genre.name)),
                    onAllSelected: () => context.go(AppRoutes.allMovies),
                  ),
                  MediaKind.series => GenreChips(
                    genres: SeriesGenre.values,
                    labelOf: (genre) => seriesGenreLabel(l10n, genre),
                    onSelected: (genre) =>
                        context.go(AppRoutes.seriesGenre(genre.name)),
                    onAllSelected: () => context.go(AppRoutes.allSeries),
                  ),
                },
              ],
            ),
          ),
          // Por último: chega depois dos gêneros e não os empurra.
          const TrendingPeople(),
        ],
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
