import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/about/presentation/screens/about_screen.dart';
import '../../features/discover/presentation/screens/discover_screen.dart';
import '../../features/movies/domain/entities/movie.dart';
import '../../features/movies/domain/entities/movie_genre.dart';
import '../../features/movies/domain/repositories/movie_repository.dart';
import '../../features/movies/domain/usecases/fits_details.dart';
import '../../features/movies/presentation/formatting/movie_genre_label.dart';
import '../../features/movies/presentation/screens/explore_movies_screen.dart';
import '../../features/movies/presentation/screens/movie_details_screen.dart';
import '../../features/movies/presentation/state/discover_notifier.dart';
import '../../features/movies/presentation/state/explore_movies_notifier.dart';
import '../../features/movies/presentation/state/movie_details_notifier.dart';
import '../../features/people/domain/repositories/person_repository.dart';
import '../../features/people/presentation/screens/person_screen.dart';
import '../../features/people/presentation/state/person_notifier.dart';
import '../../features/people/presentation/state/trending_people_notifier.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/search/presentation/state/search_notifier.dart';
import '../../features/series/domain/entities/series.dart';
import '../../features/series/domain/entities/series_genre.dart';
import '../../features/series/domain/repositories/series_repository.dart';
import '../../features/series/presentation/formatting/series_genre_label.dart';
import '../../features/series/presentation/screens/explore_series_screen.dart';
import '../../features/series/presentation/screens/season_screen.dart';
import '../../features/series/presentation/screens/series_details_screen.dart';
import '../../features/series/presentation/state/explore_series_notifier.dart';
import '../../features/series/presentation/state/season_notifier.dart';
import '../../features/series/presentation/state/series_details_notifier.dart';
import '../../features/series/presentation/state/series_discover_notifier.dart';
import '../../features/shelf/data/sources/tmdb_movie_copy_source.dart';
import '../../features/shelf/data/sources/tmdb_series_copy_source.dart';
import '../../features/shelf/domain/entities/movie_list.dart';
import '../../features/shelf/domain/repositories/shelf_repository.dart';
import '../../features/shelf/domain/repositories/title_copy_source.dart';
import '../../features/shelf/domain/usecases/was_watched.dart';
import '../../features/shelf/presentation/screens/movie_list_screen.dart';
import '../../features/shelf/presentation/screens/shelf_screen.dart';
import '../../features/streamings/domain/repositories/streaming_services_repository.dart';
import '../../features/streamings/presentation/screens/streamings_screen.dart';
import '../../features/streamings/presentation/state/streaming_services_notifier.dart';
import '../../features/tonight/domain/entities/suggestion.dart';
import '../../features/tonight/presentation/screens/tonight_kinds.dart';
import '../../features/tonight/presentation/screens/tonight_screen.dart';
import '../../features/tonight/presentation/state/tonight_notifier.dart';
import '../../l10n/app_localizations.dart';
import '../details/cast_member.dart';
import '../explore/title_filter.dart';
import '../media/by_media_kind.dart';
import '../media/media_kind.dart';
import '../paging/paged_result.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'not_found_screen.dart';

/// As dependências chegam já montadas pelo `main.dart` (ou por fakes nos
/// testes).
GoRouter createAppRouter({
  required MovieRepository movieRepository,
  required SeriesRepository seriesRepository,
  required PersonRepository personRepository,
  required StreamingServicesRepository streamingServicesRepository,
  required String appVersion,
}) {
  // Cada origem tem as suas: o voltar devolve a tela de onde a pessoa saiu.
  List<RouteBase> detailsRoutes() => [
    _movieDetailsRoute(movieRepository),
    _seriesDetailsRoute(seriesRepository),
    _seasonRoute(seriesRepository),
    _personRoute(personRepository),
  ];
  return GoRouter(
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
            ...detailsRoutes(),
            for (final kind in MediaKind.values)
              _drawRoute(kind, movieRepository, seriesRepository),
            _streamingsRoute(streamingServicesRepository),
          ],
        ),
        tabBranch(
          path: AppRoutes.search,
          root: MultiProvider(
            providers: [
              ChangeNotifierProvider(
                create: (_) => SearchNotifier(
                  movieRepository: movieRepository,
                  seriesRepository: seriesRepository,
                  personRepository: personRepository,
                ),
              ),
              ChangeNotifierProvider(
                create: (_) =>
                    TrendingPeopleNotifier(repository: personRepository),
              ),
            ],
            child: const SearchScreen(),
          ),
          routes: [
            ...detailsRoutes(),
            _movieGenreRoute(movieRepository),
            _seriesGenreRoute(seriesRepository),
            _streamingsRoute(streamingServicesRepository),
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
            ...detailsRoutes(),
            _movieListRoute(
              movieRepository,
              seriesRepository,
              routes: detailsRoutes(),
            ),
          ],
        ),
        tabBranch(
          path: AppRoutes.profile,
          root: const ProfileScreen(),
          routes: [
            _aboutRoute(appVersion),
            _streamingsRoute(streamingServicesRepository),
          ],
        ),
      ]),
    ],
  );
}

/// Sub-rota de uma aba: empilha os detalhes sobre a grade, que fica viva por
/// baixo com a rolagem.
GoRoute _movieDetailsRoute(MovieRepository movieRepository) => GoRoute(
  path: 'filme/:id',
  // O go_router 18.1.0 procura o `MaterialApp` do pacote `material_ui`, e não
  // o do `flutter/material.dart`; sem achá-lo, monta páginas sem transição,
  // e o Hero não voa. A página do Material vem daqui, explícita.
  pageBuilder: (context, state) {
    final movieId = _tmdbIdOf(state.pathParameters['id']!);
    return MaterialPage(
      key: state.pageKey,
      child: MultiProvider(
        // O go_router reaproveita a página quando só o `:id` muda (a chave dela
        // é o caminho-padrão); com a chave pelo id, outro filme é outro notifier.
        key: ValueKey(state.pathParameters['id']),
        providers: [
          // A saga carrega à parte, quando o filme tem uma.
          Provider<MovieRepository>.value(value: movieRepository),
          ChangeNotifierProvider(
            create: (_) {
              final notifier = MovieDetailsNotifier(
                repository: movieRepository,
                movieId: movieId,
              );
              unawaited(notifier.load());
              return notifier;
            },
          ),
        ],
        // O filme tocado na grade vem no `extra`, para o pôster já estar no
        // lugar quando o Hero voa. A URL direta chega sem ele, e um filme de
        // outro id não serve: o pôster seria o errado.
        child: MovieDetailsScreen(
          onMovieTap: (movie) => _openOnTop(
            context,
            from: state,
            location: AppRoutes.movieDetails(_originOf(state), movie.id),
            extra: movie,
          ),
          onCastTap: (member) => _openPerson(context, state, member),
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
    final seriesId = _tmdbIdOf(state.pathParameters['id']!);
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
          onCastTap: (member) => _openPerson(context, state, member),
          onSeasonTap: (season) => _openOnTop(
            context,
            from: state,
            location: AppRoutes.season(
              _originOf(state),
              seriesId!,
              season.number,
            ),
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

/// Os episódios de uma temporada. É irmã da rota da série, e não filha: a
/// série já está na pilha de quem tocou na temporada.
GoRoute _seasonRoute(SeriesRepository seriesRepository) => GoRoute(
  path: 'serie/:id/temporada/:season',
  pageBuilder: (_, state) {
    final id = state.pathParameters['id']!;
    final season = state.pathParameters['season']!;
    return MaterialPage(
      key: state.pageKey,
      child: ChangeNotifierProvider(
        key: ValueKey((id, season)),
        create: (_) {
          final notifier = SeasonNotifier(
            repository: seriesRepository,
            seriesId: _tmdbIdOf(id),
            seasonNumber: _tmdbIdOf(season),
          );
          unawaited(notifier.load());
          return notifier;
        },
        child: const SeasonScreen(),
      ),
    );
  },
);

/// Página de uma pessoa do elenco, com as mesmas regras da rota do filme.
GoRoute _personRoute(PersonRepository personRepository) => GoRoute(
  path: 'pessoa/:id',
  pageBuilder: (context, state) => MaterialPage(
    key: state.pageKey,
    child: ChangeNotifierProvider(
      key: ValueKey(state.pathParameters['id']),
      create: (_) {
        final notifier = PersonNotifier(
          repository: personRepository,
          personId: _tmdbIdOf(state.pathParameters['id']!),
        );
        unawaited(notifier.load());
        return notifier;
      },
      child: PersonScreen(
        onMovieTap: (movie) => _openOnTop(
          context,
          from: state,
          location: AppRoutes.movieDetails(_originOf(state), movie.id),
          extra: movie,
        ),
        onSeriesTap: (series) => _openOnTop(
          context,
          from: state,
          location: AppRoutes.seriesDetails(_originOf(state), series.id),
          extra: series,
        ),
      ),
    ),
  ),
);

void _openPerson(BuildContext context, GoRouterState from, CastMember member) =>
    _openOnTop(
      context,
      from: from,
      location: AppRoutes.person(_originOf(from), member.id),
    );

bool _isGenre(GoRouterState state, Enum? genre) =>
    genre != null || state.pathParameters['genre'] == AppRoutes.allGenres;

/// A grade de um gênero. Um nome que não é de gênero nenhum volta à Buscar.
GoRoute _movieGenreRoute(MovieRepository movieRepository) => GoRoute(
  path: 'genero/filmes/:genre',
  redirect: (_, state) =>
      _isGenre(state, _movieGenreOf(state)) ? null : AppRoutes.search,
  pageBuilder: (context, state) => MaterialPage(
    key: state.pageKey,
    child: ChangeNotifierProvider(
      key: ValueKey(state.pathParameters['genre']),
      create: (_) {
        final notifier = ExploreMoviesNotifier(
          repository: movieRepository,
          genre: _movieGenreOf(state),
        );
        unawaited(notifier.load());
        return notifier;
      },
      child: ExploreMoviesScreen(
        onChooseStreamings: () =>
            _chooseStreamings(context, state, AppRoutes.searchStreamings),
        onMovieTap: (movie) => _openOnTop(
          context,
          from: state,
          location: AppRoutes.movieDetails(AppRoutes.search, movie.id),
          extra: movie,
        ),
      ),
    ),
  ),
);

MovieGenre? _movieGenreOf(GoRouterState state) =>
    MovieGenre.values.asNameMap()[state.pathParameters['genre']];

/// A grade de um gênero de séries. Um nome que não é de gênero nenhum volta à Buscar.
GoRoute _seriesGenreRoute(SeriesRepository seriesRepository) => GoRoute(
  path: 'genero/series/:genre',
  redirect: (_, state) =>
      _isGenre(state, _seriesGenreOf(state)) ? null : AppRoutes.search,
  pageBuilder: (context, state) => MaterialPage(
    key: state.pageKey,
    child: ChangeNotifierProvider(
      key: ValueKey(state.pathParameters['genre']),
      create: (_) {
        final notifier = ExploreSeriesNotifier(
          repository: seriesRepository,
          genre: _seriesGenreOf(state),
        );
        unawaited(notifier.load());
        return notifier;
      },
      child: ExploreSeriesScreen(
        onChooseStreamings: () =>
            _chooseStreamings(context, state, AppRoutes.searchStreamings),
        onSeriesTap: (series) => _openOnTop(
          context,
          from: state,
          location: AppRoutes.seriesDetails(AppRoutes.search, series.id),
          extra: series,
        ),
      ),
    ),
  ),
);

SeriesGenre? _seriesGenreOf(GoRouterState state) =>
    SeriesGenre.values.asNameMap()[state.pathParameters['genre']];

/// "O que ver hoje?", aberto em filmes ou em séries.
GoRoute _drawRoute(
  MediaKind initialKind,
  MovieRepository movies,
  SeriesRepository series,
) => GoRoute(
  path: switch (initialKind) {
    MediaKind.movies => 'sortear/filmes',
    MediaKind.series => 'sortear/series',
  },
  pageBuilder: (_, state) => MaterialPage(
    key: state.pageKey,
    child: TonightKinds(
      initialKind: initialKind,
      builder:
          (
            kind, {
            required streamings,
            required selectorKey,
            required onKindSelected,
          }) => switch (kind) {
            MediaKind.movies => _movieDraw(
              movies,
              from: state,
              streamings: streamings,
              selectorKey: selectorKey,
              onKindSelected: onKindSelected,
            ),
            MediaKind.series => _seriesDraw(
              series,
              from: state,
              streamings: streamings,
              selectorKey: selectorKey,
              onKindSelected: onKindSelected,
            ),
          },
    ),
  ),
);

typedef _OnKindSelected = void Function(MediaKind kind, Set<int> streamings);

Widget _movieDraw(
  MovieRepository movies, {
  required GoRouterState from,
  required Set<int> streamings,
  required GlobalKey selectorKey,
  required _OnKindSelected onKindSelected,
}) => _draw<Movie, MovieGenre>(
  kind: MediaKind.movies,
  streamings: streamings,
  explore: movies.explore,
  suggestionOf: (movie) => Suggestion(
    id: movie.id,
    title: movie.title,
    posterPath: movie.posterPath,
    date: movie.releaseDate,
    voteAverage: movie.voteAverage,
  ),
  fits: (id, filter) => FitsDetails(movies)(id, filter),
  screen: (context, l10n) => TonightScreen<MovieGenre>(
    genres: MovieGenre.values,
    genreLabelOf: (genre) => movieGenreLabel(l10n, genre),
    kind: MediaKind.movies,
    selectorKey: selectorKey,
    onKindSelected: onKindSelected,
    untitledLabel: l10n.movieUntitled,
    placeholderIcon: Icons.movie_outlined,
    onOpen: (drawn) => _openOnTop(
      context,
      from: from,
      location: AppRoutes.movieDetails(AppRoutes.discover, drawn.id),
      extra: Movie(
        id: drawn.id,
        title: drawn.title,
        posterPath: drawn.posterPath,
        releaseDate: drawn.date,
        voteAverage: drawn.voteAverage,
      ),
    ),
    onChooseStreamings: () =>
        _chooseStreamings(context, from, AppRoutes.discoverStreamings),
  ),
);

Widget _seriesDraw(
  SeriesRepository series, {
  required GoRouterState from,
  required Set<int> streamings,
  required GlobalKey selectorKey,
  required _OnKindSelected onKindSelected,
}) => _draw<Series, SeriesGenre>(
  kind: MediaKind.series,
  streamings: streamings,
  explore: series.explore,
  suggestionOf: (one) => Suggestion(
    id: one.id,
    title: one.name,
    posterPath: one.posterPath,
    date: one.firstAirDate,
    voteAverage: one.voteAverage,
  ),
  fits: (_, _) async => true,
  screen: (context, l10n) => TonightScreen<SeriesGenre>(
    genres: SeriesGenre.values,
    genreLabelOf: (genre) => seriesGenreLabel(l10n, genre),
    kind: MediaKind.series,
    selectorKey: selectorKey,
    onKindSelected: onKindSelected,
    untitledLabel: l10n.seriesUntitled,
    placeholderIcon: Icons.tv_outlined,
    onOpen: (drawn) => _openOnTop(
      context,
      from: from,
      location: AppRoutes.seriesDetails(AppRoutes.discover, drawn.id),
      extra: Series(
        id: drawn.id,
        name: drawn.title,
        posterPath: drawn.posterPath,
        firstAirDate: drawn.date,
        voteAverage: drawn.voteAverage,
      ),
    ),
    onChooseStreamings: () =>
        _chooseStreamings(context, from, AppRoutes.discoverStreamings),
  ),
);

/// O sorteio de um dos dois tipos. Pula o que tem a marca Já vi na Estante
/// daquele [kind].
Widget _draw<T, G extends Object>({
  required MediaKind kind,
  required Set<int> streamings,
  required Future<PagedResult<T>> Function(
    G? genre,
    TitleFilter filter, {
    required int page,
  })
  explore,
  required Suggestion Function(T title) suggestionOf,
  required Future<bool> Function(int id, TitleFilter filter) fits,
  required Widget Function(BuildContext context, AppLocalizations l10n) screen,
}) => ChangeNotifierProvider(
  // Sem ela, a troca de tipo poderia reaproveitar o sorteio do outro.
  key: ValueKey(kind),
  create: (context) {
    final notifier = TonightNotifier<G>(
      explore: (genre, filter, {required page}) async {
        final titles = await explore(genre, filter, page: page);
        return PagedResult(
          items: titles.items.map(suggestionOf).toList(),
          page: titles.page,
          totalPages: titles.totalPages,
        );
      },
      wasSeen: WasWatched(
        context.read<ByMediaKind<ShelfRepository>>().of(kind),
      ).call,
      fits: fits,
      random: Random(),
      now: DateTime.now,
      streamings: streamings,
    );
    unawaited(notifier.draw());
    return notifier;
  },
  child: Builder(
    builder: (context) => screen(context, AppLocalizations.of(context)),
  ),
);

/// Uma lista personalizada (decisão 019), com os Detalhes empilhados nela.
/// A renovação das cópias vencidas usa o mesmo TMDB da aba: o provider da
/// aba não chega às sub-rotas.
GoRoute _movieListRoute(
  MovieRepository movieRepository,
  SeriesRepository seriesRepository, {
  required List<RouteBase> routes,
}) => GoRoute(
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
  routes: routes,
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

/// A escolha dos serviços de streaming, no Perfil, na Buscar e no sorteio.
GoRoute _streamingsRoute(StreamingServicesRepository repository) => GoRoute(
  path: 'streamings',
  pageBuilder: (_, state) => MaterialPage(
    key: state.pageKey,
    child: ChangeNotifierProvider(
      create: (_) {
        final notifier = StreamingServicesNotifier(repository: repository);
        unawaited(notifier.load());
        return notifier;
      },
      child: const StreamingsScreen(),
    ),
  ),
);

/// Abre a escolha dos serviços sobre a grade e termina na volta. O toque
/// repetido é ignorado, como no [_openOnTop].
Future<void> _chooseStreamings(
  BuildContext context,
  GoRouterState from,
  String location,
) async {
  final router = GoRouter.of(context);
  if (router.state.pageKey != from.pageKey) return;
  await router.push<void>(location);
}

/// Empilha um título ou uma pessoa sobre a tela de [from]. O `go` trocaria o
/// conteúdo na mesma tela, e o voltar pularia o anterior.
///
/// Cada `push` abre mais uma tela, então o segundo toque de um toque duplo é
/// ignorado: ele vem de uma tela que já não é a de cima.
void _openOnTop(
  BuildContext context, {
  required GoRouterState from,
  required String location,
  Object? extra,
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
int? _tmdbIdOf(String raw) =>
    _digitsOnly.hasMatch(raw) ? int.tryParse(raw, radix: 10) : null;

final _digitsOnly = RegExp(r'^\d+$');
