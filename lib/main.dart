import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/app_check/app_check_activation.dart';
import 'core/app_check/app_check_attestation.dart';
import 'core/bootstrap/app_bootstrap.dart';
import 'core/config/app_config.dart';
import 'core/error/error_handlers.dart';
import 'core/error/secret_redactor.dart';
import 'core/firestore/user_data_write_lock.dart';
import 'core/l10n/app_locale.dart';
import 'core/licenses/font_licenses.dart';
import 'core/links/external_link_opener.dart';
import 'core/links/url_launcher_link_opener.dart';
import 'core/media/by_media_kind.dart';
import 'core/media/media_kind.dart';
import 'core/network/tmdb_client.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/gateways/cloud_firestore_account_documents.dart';
import 'features/auth/data/gateways/firebase_auth_sdk_gateway.dart';
import 'features/auth/data/gateways/firestore_account_cache.dart';
import 'features/auth/data/gateways/google_sign_in_sdk_gateway.dart';
import 'features/auth/data/repositories/firebase_auth_repository.dart';
import 'features/auth/data/repositories/unavailable_auth_repository.dart';
import 'features/auth/data/stale_account_cache.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/state/account_photo_cleaner.dart';
import 'features/auth/presentation/state/session_notifier.dart';
import 'features/diagnostics/data/gateways/firebase_crashlytics_sdk_gateway.dart';
import 'features/diagnostics/data/repositories/crashlytics_reporting_repository.dart';
import 'features/diagnostics/data/repositories/unavailable_crash_reporting_repository.dart';
import 'features/diagnostics/domain/repositories/crash_reporting_repository.dart';
import 'features/diagnostics/domain/usecases/report_unhandled_error.dart';
import 'features/diagnostics/presentation/state/crash_reporting_consent_notifier.dart';
import 'features/movies/data/datasources/movie_remote_data_source.dart';
import 'features/movies/data/repositories/tmdb_movie_repository.dart';
import 'features/movies/domain/repositories/movie_repository.dart';
import 'features/people/data/datasources/person_remote_data_source.dart';
import 'features/people/data/repositories/tmdb_person_repository.dart';
import 'features/people/domain/repositories/person_repository.dart';
import 'features/series/data/datasources/series_remote_data_source.dart';
import 'features/series/data/repositories/tmdb_series_repository.dart';
import 'features/series/domain/repositories/series_repository.dart';
import 'features/shelf/data/gateways/cloud_firestore_movie_lists_gateway.dart';
import 'features/shelf/data/gateways/cloud_firestore_shelf_gateway.dart';
import 'features/shelf/data/repositories/firestore_movie_lists_repository.dart';
import 'features/shelf/data/repositories/firestore_shelf_repository.dart';
import 'features/shelf/data/repositories/unavailable_movie_lists_repository.dart';
import 'features/shelf/data/repositories/unavailable_shelf_repository.dart';
import 'features/shelf/domain/repositories/movie_lists_repository.dart';
import 'features/shelf/domain/repositories/shelf_repository.dart';
import 'features/streamings/data/repositories/local_my_streamings_repository.dart';
import 'features/streamings/data/repositories/tmdb_streaming_services_repository.dart';
import 'features/streamings/domain/repositories/my_streamings_repository.dart';
import 'features/streamings/domain/repositories/streaming_services_repository.dart';
import 'features/streamings/presentation/state/my_streamings_notifier.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Até o Firebase subir, só o log local (em debug).
  registerErrorHandlers(report: localErrorLog());
  registerFontLicenses();
  await bootstrapApp(
    initialize: _initializeFirebase,
    run: () {
      final firebaseAvailable = Firebase.apps.isNotEmpty;
      final crashReporting = composeCrashReportingRepository(
        firebaseAvailable: firebaseAvailable,
        connect: () => CrashlyticsReportingRepository(
          FirebaseCrashlyticsSdkGateway(FirebaseCrashlytics.instance),
        ),
      );
      registerErrorHandlers(
        report: reportToAll([
          localErrorLog(),
          ReportUnhandledError(crashReporting, redact: redactSecrets).call,
        ]),
      );
      final writeLock = UserDataWriteLock();
      ShelfRepository shelfOf(MediaKind kind) => composeShelfRepository(
        firebaseAvailable: firebaseAvailable,
        connect: () => _connectFirestoreShelf(kind, writeLock),
      );
      final shelves = ByMediaKind(
        movies: shelfOf(MediaKind.movies),
        series: shelfOf(MediaKind.series),
      );
      final movieListsRepository = composeMovieListsRepository(
        firebaseAvailable: firebaseAvailable,
        connect: () => _connectFirestoreLists(writeLock),
      );
      final tmdb = _composeTmdbClient();
      runApp(
        MainApp(
          movieRepository: TmdbMovieRepository(
            remote: MovieRemoteDataSource(client: tmdb),
          ),
          seriesRepository: TmdbSeriesRepository(
            remote: SeriesRemoteDataSource(client: tmdb),
          ),
          personRepository: TmdbPersonRepository(
            remote: PersonRemoteDataSource(client: tmdb),
          ),
          authRepository: composeAuthRepository(
            firebaseAvailable: firebaseAvailable,
            connect: () => _connectFirebaseAuth(
              () => closeUserDataStreams(shelves, movieListsRepository),
              writeLock,
            ),
          ),
          shelves: shelves,
          movieListsRepository: movieListsRepository,
          linkOpener: UrlLauncherLinkOpener(),
          appVersion: AppConfig.appVersion,
          evictPhoto: _evictCachedImage,
          crashReportingRepository: crashReporting,
          streamingServicesRepository: TmdbStreamingServicesRepository(
            client: tmdb,
          ),
          myStreamingsRepository: const LocalMyStreamingsRepository(),
        ),
      );
    },
    report: localErrorLog(),
  );
}

Future<void> _initializeFirebase() => initializeWithAppCheck(
  initializeFirebase: () =>
      Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
  activateAppCheck: _activateAppCheck,
);

// Debug e profile usam o provedor de debug; só o release atesta com o Play
// Integrity (decisão 023).
Future<void> _activateAppCheck() {
  final attestation = chooseAttestation(
    debugToken: AppConfig.appCheckDebugToken,
    buildMode: kReleaseMode ? BuildMode.release : BuildMode.development,
  );
  return FirebaseAppCheck.instance.activate(
    providerAndroid: androidProviderFor(attestation),
  );
}

// Único ponto que monta as dependências concretas (CLAUDE.md). O
// `http.Client` vive o app inteiro, por isso não é fechado.
TmdbClient _composeTmdbClient() =>
    TmdbClient(httpClient: http.Client(), config: AppConfig.fromEnvironment());

/// Sem o Firebase (o `bootstrapApp` sobe o app mesmo com falha no
/// `initializeApp`), [connect] não é chamado: o `FirebaseFirestore.instance`
/// lançaria `no-app` e derrubaria o app inteiro.
@visibleForTesting
ShelfRepository composeShelfRepository({
  required bool firebaseAvailable,
  required ShelfRepository Function() connect,
}) => firebaseAvailable ? connect() : const UnavailableShelfRepository();

/// Sem o Firebase, [connect] não é chamado, como na Estante.
@visibleForTesting
MovieListsRepository composeMovieListsRepository({
  required bool firebaseAvailable,
  required MovieListsRepository Function() connect,
}) => firebaseAvailable ? connect() : const UnavailableMovieListsRepository();

/// Os streams das duas Estantes e das listas, que o logout fecha antes de limpar o
/// cache do Firestore (decisão 010).
@visibleForTesting
Future<void> closeUserDataStreams(
  ByMediaKind<ShelfRepository> shelves,
  MovieListsRepository lists,
) async {
  // A falha de um não pode deixar os outros ouvindo durante o `terminate()`.
  try {
    await shelves.movies.closeStreams();
  } finally {
    try {
      await shelves.series.closeStreams();
    } finally {
      await lists.closeStreams();
    }
  }
}

/// Sem o Firebase, [connect] não é chamado: o `FirebaseAuth.instance`
/// lançaria `no-app` e derrubaria o app inteiro.
@visibleForTesting
AuthRepository composeAuthRepository({
  required bool firebaseAvailable,
  required AuthRepository Function() connect,
}) => firebaseAvailable ? connect() : const UnavailableAuthRepository();

/// Sem o Firebase, [connect] não é chamado: o `FirebaseCrashlytics.instance`
/// lançaria `no-app`.
@visibleForTesting
CrashReportingRepository composeCrashReportingRepository({
  required bool firebaseAvailable,
  required CrashReportingRepository Function() connect,
}) =>
    firebaseAvailable ? connect() : const UnavailableCrashReportingRepository();

// A foto da conta só fica no cache em memória (ver `AccountAvatar`).
void _evictCachedImage(String url) => unawaited(NetworkImage(url).evict());

// O logout fecha os streams das Estantes e das listas antes de limpar o cache
// do Firestore (decisão 010). No início, o cache de uma conta que já saiu é
// limpo, caso a limpeza do último logout tenha falhado.
AuthRepository _connectFirebaseAuth(
  Future<void> Function() closeStreams,
  UserDataWriteLock writeLock,
) {
  final firestore = FirebaseFirestore.instance;
  final cache = FirestoreAccountCache(
    closeStreams: closeStreams,
    terminate: firestore.terminate,
    clearPersistence: firestore.clearPersistence,
    waitForPendingWrites: firestore.waitForPendingWrites,
  );
  final repository = FirebaseAuthRepository(
    firebase: FirebaseAuthSdkGateway(FirebaseAuth.instance),
    google: GoogleSignInSdkGateway(GoogleSignIn.instance),
    cache: cache,
    documents: cloudFirestoreAccountDocuments(firestore),
    reportError: localErrorLog(),
    writeLock: writeLock,
  );
  unawaited(
    clearStaleAccountCache(account: repository.authStateChanges, cache: cache),
  );
  return repository;
}

// O `uid` é lido a cada chamada, e não guardado: a conta pode mudar
// (decisão 013).
ShelfRepository _connectFirestoreShelf(
  MediaKind kind,
  UserDataWriteLock writeLock,
) => FirestoreShelfRepository(
  writeLock: writeLock,
  gateway: CloudFirestoreShelfGateway(
    firestore: FirebaseFirestore.instance,
    kind: kind,
  ),
  currentUid: () => FirebaseAuth.instance.currentUser?.uid,
);

// As escritas num filme vão pelo mesmo gateway da Estante (decisão 019).
MovieListsRepository _connectFirestoreLists(UserDataWriteLock writeLock) =>
    FirestoreMovieListsRepository(
      lists: CloudFirestoreMovieListsGateway(
        firestore: FirebaseFirestore.instance,
      ),
      movies: CloudFirestoreShelfGateway(
        firestore: FirebaseFirestore.instance,
        kind: MediaKind.movies,
      ),
      currentUid: () => FirebaseAuth.instance.currentUser?.uid,
      writeLock: writeLock,
    );

class MainApp extends StatefulWidget {
  const MainApp({
    required this.movieRepository,
    required this.seriesRepository,
    required this.personRepository,
    required this.authRepository,
    required this.shelves,
    required this.movieListsRepository,
    required this.linkOpener,
    required this.appVersion,
    required this.evictPhoto,
    required this.crashReportingRepository,
    required this.streamingServicesRepository,
    required this.myStreamingsRepository,
    super.key,
  });

  final MovieRepository movieRepository;
  final SeriesRepository seriesRepository;
  final PersonRepository personRepository;
  final AuthRepository authRepository;
  final ByMediaKind<ShelfRepository> shelves;
  final MovieListsRepository movieListsRepository;
  final ExternalLinkOpener linkOpener;
  final String appVersion;

  /// Tira uma imagem do cache. Serve para apagar a foto da conta no logout.
  final void Function(String url) evictPhoto;
  final CrashReportingRepository crashReportingRepository;
  final StreamingServicesRepository streamingServicesRepository;
  final MyStreamingsRepository myStreamingsRepository;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  // Criado uma vez só: recriar o router a cada build perderia a pilha de
  // navegação.
  late final GoRouter _router = createAppRouter(
    movieRepository: widget.movieRepository,
    seriesRepository: widget.seriesRepository,
    personRepository: widget.personRepository,
    streamingServicesRepository: widget.streamingServicesRepository,
    appVersion: widget.appVersion,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Acima do `MaterialApp`, para alcançar as rotas de todas as abas.
    return MultiProvider(
      providers: [
        Provider<ExternalLinkOpener>.value(value: widget.linkOpener),
        Provider<AuthRepository>.value(value: widget.authRepository),
        Provider<ByMediaKind<ShelfRepository>>.value(value: widget.shelves),
        Provider<MovieListsRepository>.value(
          value: widget.movieListsRepository,
        ),
        // Não preguiçoso: a sessão passa a ouvir a conta desde o início, e
        // não só quando a primeira tela a pedir.
        ChangeNotifierProvider(
          create: (_) {
            final session = SessionNotifier(repository: widget.authRepository);
            // Ouve a sessão enquanto ela existir; some junto no dispose dela.
            AccountPhotoCleaner(session: session, evict: widget.evictPhoto);
            return session;
          },
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (_) => CrashReportingConsentNotifier(
            repository: widget.crashReportingRepository,
          ),
        ),
        // Não preguiçoso: o primeiro toque no filtro já precisa saber se há
        // serviços escolhidos.
        ChangeNotifierProvider(
          create: (_) {
            final mine = MyStreamingsNotifier(
              repository: widget.myStreamingsRepository,
            );
            unawaited(mine.load());
            return mine;
          },
          lazy: false,
        ),
      ],
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        theme: AppTheme.dark(),
        locale: AppLocale.locale,
        supportedLocales: AppLocale.supportedLocales,
        localizationsDelegates: AppLocale.delegates,
        routerConfig: _router,
      ),
    );
  }
}
