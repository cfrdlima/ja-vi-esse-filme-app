import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/about/presentation/screens/about_screen.dart';
import '../../features/discover/presentation/screens/discover_screen.dart';
import '../../features/movies/domain/entities/movie.dart';
import '../../features/movies/domain/repositories/movie_repository.dart';
import '../../features/movies/presentation/screens/movie_details_screen.dart';
import '../../features/movies/presentation/state/discover_notifier.dart';
import '../../features/movies/presentation/state/movie_details_notifier.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/search/presentation/state/search_notifier.dart';
import '../../features/series/domain/entities/series.dart';
import '../../features/series/domain/repositories/series_repository.dart';
import '../../features/series/presentation/screens/series_details_screen.dart';
import '../../features/series/presentation/state/series_details_notifier.dart';
import '../../features/series/presentation/state/series_discover_notifier.dart';
import '../../features/shelf/data/sources/tmdb_movie_copy_source.dart';
import '../../features/shelf/data/sources/tmdb_series_copy_source.dart';
import '../../features/shelf/domain/entities/movie_list.dart';
import '../../features/shelf/domain/repositories/title_copy_source.dart';
import '../../features/shelf/presentation/screens/movie_list_screen.dart';
import '../../features/shelf/presentation/screens/shelf_screen.dart';
import '../media/by_media_kind.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'not_found_screen.dart';

/// As dependências chegam já montadas pelo `main.dart` (ou por fakes nos
/// testes).
GoRouter createAppRouter({
  required MovieRepository movieRepository,
  required SeriesRepository seriesRepository,
  required String appVersion,
}) => GoRouter(
  initialLocation: AppRoutes.discover,
  errorBuilder: (context, _) =>
      NotFoundScreen(onGoHome: () => context.go(AppRoutes.discover)),
  routes: [
    appShellRoute([
      firstTabBranch(
        path: AppRoutes.discover,
        // O shell mantém a aba viva, então a lista e a rolagem sobrevivem à
        // troca de aba.
        root: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => DiscoverNotifier(repository: movieRepository),
            ),
            // Preguiçoso, que é o padrão: as séries só são pedidas ao TMDB
            // quando a pessoa abre Séries.
            ChangeNotifierProvider(
              create: (_) =>
                  SeriesDiscoverNotifier(repository: seriesRepository),
            ),
          ],
          child: const DiscoverScreen(),
        ),
        routes: [
          _movieDetailsRoute(movieRepository),
          _seriesDetailsRoute(seriesRepository),
        ],
      ),
      tabBranch(
        path: AppRoutes.search,
        root: ChangeNotifierProvider(
          create: (_) => SearchNotifier(
            movieRepository: movieRepository,
            seriesRepository: seriesRepository,
          ),
          child: const SearchScreen(),
        ),
        routes: [
          _movieDetailsRoute(movieRepository),
          _seriesDetailsRoute(seriesRepository),
        ],
      ),
      tabBranch(
        path: AppRoutes.shelf,
        // A renovação das cópias vencidas busca no mesmo TMDB dos Detalhes
        // (decisão 013).
        root: Provider<ByMediaKind<TitleCopySource>>(
          create: (_) => _copySources(movieRepository, seriesRepository),
          child: const ShelfScreen(),
        ),
        routes: [
          _movieDetailsRoute(movieRepository),
          _seriesDetailsRoute(seriesRepository),
          _movieListRoute(movieRepository, seriesRepository),
        ],
      ),
      tabBranch(
        path: AppRoutes.profile,
        root: const ProfileScreen(),
        routes: [_aboutRoute(appVersion)],
      ),
    ]),
  ],
);

/// Sub-rota de uma aba: empilha os detalhes sobre a grade, que fica viva por
/// baixo com a rolagem.
GoRoute _movieDetailsRoute(MovieRepository movieRepository) => GoRoute(
  path: 'filme/:id',
  // O go_router 18.1.0 procura o `MaterialApp` do pacote `material_ui`, e não
  // o do `flutter/material.dart`; sem achá-lo, monta páginas sem transição,
  // e o Hero não voa. A página do Material vem daqui, explícita.
  pageBuilder: (context, state) {
    final movieId = _titleIdOf(state.pathParameters['id']!);
    return MaterialPage(
      key: state.pageKey,
      child: ChangeNotifierProvider(
        // O go_router reaproveita a página quando só o `:id` muda (a chave dela
        // é o caminho-padrão); com a chave pelo id, outro filme é outro notifier.
        key: ValueKey(state.pathParameters['id']),
        create: (_) {
          final notifier = MovieDetailsNotifier(
            repository: movieRepository,
            movieId: movieId,
          );
          unawaited(notifier.load());
          return notifier;
        },
        // O filme tocado na grade vem no `extra`, para o pôster já estar no
        // lugar quando o Hero voa. A URL direta chega sem ele, e um filme de
        // outro id não serve: o pôster seria o errado.
        child: MovieDetailsScreen(
          onRecommendedTap: (movie) => _openOnTop(
            context,
            from: state,
            location: AppRoutes.movieDetails(_originOf(state), movie.id),
            extra: movie,
          ),
          preview: switch (state.extra) {
            final Movie movie when movie.id == movieId => movie,
            _ => null,
          },
        ),
      ),
    );
  },
);

/// Detalhes da série, com as mesmas regras da rota do filme.
GoRoute _seriesDetailsRoute(SeriesRepository seriesRepository) => GoRoute(
  path: 'serie/:id',
  pageBuilder: (context, state) {
    final seriesId = _titleIdOf(state.pathParameters['id']!);
    return MaterialPage(
      key: state.pageKey,
      child: ChangeNotifierProvider(
        key: ValueKey(state.pathParameters['id']),
        create: (_) {
          final notifier = SeriesDetailsNotifier(
            repository: seriesRepository,
            seriesId: seriesId,
          );
          unawaited(notifier.load());
          return notifier;
        },
        child: SeriesDetailsScreen(
          onRecommendedTap: (series) => _openOnTop(
            context,
            from: state,
            location: AppRoutes.seriesDetails(_originOf(state), series.id),
            extra: series,
          ),
          preview: switch (state.extra) {
            final Series series when series.id == seriesId => series,
            _ => null,
          },
        ),
      ),
    );
  },
);

/// Uma lista personalizada (decisão 019), com os Detalhes empilhados nela.
/// A renovação das cópias vencidas usa o mesmo TMDB da aba: o provider da
/// aba não chega às sub-rotas.
GoRoute _movieListRoute(
  MovieRepository movieRepository,
  SeriesRepository seriesRepository,
) => GoRoute(
  path: 'listas/:listId',
  pageBuilder: (_, state) => MaterialPage(
    key: state.pageKey,
    child: Provider<ByMediaKind<TitleCopySource>>(
      create: (_) => _copySources(movieRepository, seriesRepository),
      child: MovieListScreen(
        // Outra lista é outro notifier, como nos Detalhes.
        key: ValueKey(state.pathParameters['listId']),
        listId: state.pathParameters['listId']!,
        initial: switch (state.extra) {
          final MovieList list => list,
          _ => null,
        },
      ),
    ),
  ),
  routes: [_movieDetailsRoute(movieRepository)],
);

ByMediaKind<TitleCopySource> _copySources(
  MovieRepository movieRepository,
  SeriesRepository seriesRepository,
) => ByMediaKind(
  movies: TmdbMovieCopySource(movies: movieRepository),
  series: TmdbSeriesCopySource(series: seriesRepository),
);

/// Sub-rota do Perfil. A página é explícita pelo mesmo motivo da rota de
/// detalhes: sem ela, o go_router 18.1.0 empilha sem transição.
GoRoute _aboutRoute(String appVersion) => GoRoute(
  path: 'sobre',
  pageBuilder: (_, state) => MaterialPage(
    key: state.pageKey,
    child: AboutScreen(appVersion: appVersion),
  ),
);

/// Empilha os Detalhes de um recomendado sobre os de [from]. O `go` trocaria o
/// título na mesma tela, e o voltar pularia o anterior.
///
/// Cada `push` abre mais uma tela, então o segundo toque de um toque duplo é
/// ignorado: ele vem de uma tela que já não é a de cima.
void _openOnTop(
  BuildContext context, {
  required GoRouterState from,
  required String location,
  required Object extra,
}) {
  final router = GoRouter.of(context);
  if (router.state.pageKey != from.pageKey) return;
  unawaited(router.push(location, extra: extra));
}

/// O caminho sobre o qual os Detalhes foram abertos, uma aba ou uma lista:
/// `/descobrir/filme/7` vem de `/descobrir`.
String _originOf(GoRouterState state) {
  final segments = state.matchedLocation.split('/');
  return segments.take(segments.length - 2).join('/');
}

/// O id vem da URL e pode ser qualquer texto. Só dígitos em base 10 viram
/// id: o `int.tryParse` sozinho aceitaria `0x1F`, `+7` e espaços. O resto
/// vira `null`, e o notifier mostra o "não encontrado" (também para id < 1).
int? _titleIdOf(String raw) =>
    _digitsOnly.hasMatch(raw) ? int.tryParse(raw, radix: 10) : null;

final _digitsOnly = RegExp(r'^\d+$');
