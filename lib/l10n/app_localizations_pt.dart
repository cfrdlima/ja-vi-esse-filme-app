// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get tabDiscover => 'Descobrir';

  @override
  String get tabSearch => 'Buscar';

  @override
  String get tabShelf => 'Estante';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get shelfTitle => 'Minha estante';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get notFoundGoHome => 'Ir para Descobrir';

  @override
  String get discoverTitle => 'Descobrir';

  @override
  String get moviesLoading => 'Carregando filmes';

  @override
  String get discoverEmpty => 'Nenhum filme por aqui agora.';

  @override
  String get mediaKindMovies => 'Filmes';

  @override
  String get mediaKindSeries => 'Séries';

  @override
  String get seriesLoading => 'Carregando séries';

  @override
  String get seriesDetailsLoading => 'Carregando a série';

  @override
  String get seriesNotFound => 'Série não encontrada.';

  @override
  String seasonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temporadas',
      one: '1 temporada',
    );
    return '$_temp0';
  }

  @override
  String get seriesUntitled => 'Série sem título';

  @override
  String get discoverSeriesEmpty => 'Nenhuma série por aqui agora.';

  @override
  String get categoryOnTheAir => 'No ar';

  @override
  String get searchTitle => 'Buscar';

  @override
  String get searchFieldLabel => 'Filme, ator ou diretor';

  @override
  String get searchSeriesFieldLabel => 'Série, ator ou diretor';

  @override
  String get searchClear => 'Limpar busca';

  @override
  String get searchIdle =>
      'Busque pelo título, em português ou no original, ou pelo nome de um ator ou diretor.';

  @override
  String get searchPeopleTitle => 'Pessoas';

  @override
  String get trendingPeopleTitle => 'Atores em alta';

  @override
  String get searchOnlyPeople =>
      'Nenhum título com esse nome. Toque numa pessoa acima para ver os trabalhos dela.';

  @override
  String seriesNextEpisode(DateTime date, int season, int number) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Próximo episódio: $dateString (temporada $season, episódio $number)';
  }

  @override
  String seriesNextSpecial(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Próximo episódio: $dateString (especial)';
  }

  @override
  String get seriesNextUnknown => 'Próximo episódio ainda sem data';

  @override
  String get seriesEnded => 'Série encerrada';

  @override
  String get seriesCanceled => 'Série cancelada';

  @override
  String searchEmpty(String query) {
    return 'Nenhum filme encontrado para “$query”. Confira a grafia ou tente o título original.';
  }

  @override
  String searchSeriesEmpty(String query) {
    return 'Nenhuma série encontrada para “$query”. Confira a grafia ou tente o título original.';
  }

  @override
  String get searchWaiting =>
      'Muitos pedidos em pouco tempo. A busca continua sozinha daqui a pouco.';

  @override
  String searchTooLong(int max) {
    return 'Use até $max caracteres na busca.';
  }

  @override
  String get categoryTrending => 'Em alta';

  @override
  String get categoryNowPlaying => 'Em cartaz';

  @override
  String get categoryUpcoming => 'Em breve';

  @override
  String get categoryTopRated => 'Melhores';

  @override
  String get loadMoreFailed => 'Não foi possível carregar mais.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String retryIn(int seconds) {
    return 'Tentar de novo em $seconds s';
  }

  @override
  String retryInSemantics(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Tentar de novo em $seconds segundos',
      one: 'Tentar de novo em 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get failureNetwork => 'Sem conexão com a internet. Confira sua rede.';

  @override
  String get failureRateLimit =>
      'Muitos pedidos em pouco tempo. Espere um pouco.';

  @override
  String get failureAccountDisabled => 'Esta conta foi desativada.';

  @override
  String get failureRecentLoginRequired =>
      'Por segurança, entre de novo com o Google para continuar.';

  @override
  String get failureAccountMismatch =>
      'Essa não é a conta que está no app. Escolha a mesma conta Google para confirmar.';

  @override
  String get failureSignInRequired =>
      'Entre com o Google para guardar seus filmes e séries.';

  @override
  String get failureListLimit =>
      'Você chegou ao limite de 50 listas. Apague uma para criar outra.';

  @override
  String get failureListFull => 'Esta lista chegou ao limite de 200 filmes.';

  @override
  String get failureGeneric => 'Algo deu errado. Tente de novo em instantes.';

  @override
  String get movieUntitled => 'Filme sem título';

  @override
  String runtimeHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String runtimeHours(int hours) {
    return '$hours h';
  }

  @override
  String runtimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String rating(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String ratingSemantics(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return 'Nota $valueString de 10';
  }

  @override
  String releaseDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String ageRating(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: 'A partir de $age anos',
      zero: 'Livre para todos',
    );
    return '$_temp0';
  }

  @override
  String ageRatingSemantics(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: 'a partir de $age anos',
      zero: 'livre para todos',
    );
    return 'Classificação indicativa: $_temp0';
  }

  @override
  String get movieDetailsLoading => 'Carregando o filme';

  @override
  String get movieNotFound => 'Filme não encontrado.';

  @override
  String get detailsOverviewTitle => 'Sinopse';

  @override
  String get detailsNoOverview => 'Sinopse não disponível.';

  @override
  String get detailsWatchTitle => 'Onde assistir';

  @override
  String get watchSubscription => 'Na assinatura';

  @override
  String get watchFree => 'De graça';

  @override
  String get watchRentOrBuy => 'Alugar ou comprar';

  @override
  String watchGroupSemantics(String group, String providers) {
    return '$group: $providers';
  }

  @override
  String get watchSource => 'Fonte: JustWatch';

  @override
  String get detailsCastTitle => 'Elenco';

  @override
  String detailsPosterOf(String title) {
    return 'Pôster de $title';
  }

  @override
  String castMemberSemantics(String name, String character) {
    return '$name, $character';
  }

  @override
  String get personLoading => 'Carregando a página da pessoa';

  @override
  String get personNotFound => 'Pessoa não encontrada.';

  @override
  String get personUnnamed => 'Pessoa sem nome';

  @override
  String personPhotoOf(String name) {
    return 'Foto de $name';
  }

  @override
  String get personBiographyTitle => 'Biografia';

  @override
  String get personNoTitles => 'Nenhum filme ou série para mostrar.';

  @override
  String get readMore => 'Ler mais';

  @override
  String get readLess => 'Ler menos';

  @override
  String get detailsTrailersTitle => 'Trailers';

  @override
  String get detailsSeasonsTitle => 'Temporadas';

  @override
  String seasonName(int number) {
    return 'Temporada $number';
  }

  @override
  String get seasonSpecials => 'Especiais';

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episódios',
      one: '1 episódio',
    );
    return '$_temp0';
  }

  @override
  String seasonSemantics(String name, String episodes) {
    return '$name, $episodes';
  }

  @override
  String get seasonLoading => 'Carregando os episódios';

  @override
  String get seasonNotFound => 'Temporada não encontrada.';

  @override
  String get seasonNoEpisodes => 'Nenhum episódio para mostrar.';

  @override
  String episodeTitle(int number, String name) {
    return '$number. $name';
  }

  @override
  String episodeUnnamed(int number) {
    return 'Episódio $number';
  }

  @override
  String get genreAction => 'Ação';

  @override
  String get genreAnimation => 'Animação';

  @override
  String get genreAdventure => 'Aventura';

  @override
  String get genreComedy => 'Comédia';

  @override
  String get genreCrime => 'Crime';

  @override
  String get genreDocumentary => 'Documentário';

  @override
  String get genreDrama => 'Drama';

  @override
  String get genreFamily => 'Família';

  @override
  String get genreFantasy => 'Fantasia';

  @override
  String get genreWestern => 'Faroeste';

  @override
  String get genreScienceFiction => 'Ficção científica';

  @override
  String get genreWar => 'Guerra';

  @override
  String get genreHistory => 'História';

  @override
  String get genreMystery => 'Mistério';

  @override
  String get genreMusic => 'Música';

  @override
  String get genreRomance => 'Romance';

  @override
  String get genreThriller => 'Suspense';

  @override
  String get genreHorror => 'Terror';

  @override
  String get genreActionAdventure => 'Ação e aventura';

  @override
  String get genreSciFiFantasy => 'Ficção e fantasia';

  @override
  String get genreWarPolitics => 'Guerra e política';

  @override
  String get genreKids => 'Infantil';

  @override
  String get genreNews => 'Notícias';

  @override
  String get genreSoap => 'Novela';

  @override
  String get genreTalk => 'Entrevistas';

  @override
  String get genreReality => 'Reality show';

  @override
  String get genresTitle => 'Ou escolha um gênero';

  @override
  String get detailsSagaTitle => 'A saga completa';

  @override
  String get sagaLoading => 'Carregando a saga';

  @override
  String get sagaCurrentMovie => 'Este filme';

  @override
  String get sagaNoDate => 'Sem data';

  @override
  String sagaMovieSemantics(String title, String note) {
    return '$title, $note';
  }

  @override
  String get detailsRecommendedTitle => 'Recomendados';

  @override
  String get detailsPhotosTitle => 'Fotos';

  @override
  String photoOf(int number, int count) {
    return 'Foto $number de $count';
  }

  @override
  String get photoPrevious => 'Foto anterior';

  @override
  String get photoNext => 'Próxima foto';

  @override
  String get trailerKindTrailer => 'Trailer';

  @override
  String get trailerKindTeaser => 'Teaser';

  @override
  String trailerSubtitle(String kind) {
    return '$kind · YouTube';
  }

  @override
  String trailerSemantics(String name, String kind) {
    return '$name, $kind. Abre no YouTube';
  }

  @override
  String trailerUnnamedSemantics(String kind) {
    return '$kind. Abre no YouTube';
  }

  @override
  String get trailerOpenFailed => 'Não foi possível abrir o trailer.';

  @override
  String get profileAboutEntry => 'Sobre o app';

  @override
  String get profileAccountLoading => 'Carregando a conta';

  @override
  String get profileSignedOutTitle => 'Entre para guardar seus filmes e séries';

  @override
  String get profileSignedOutBody =>
      'Com a conta, o que você já viu, quer ver e favoritou fica guardado e aparece em qualquer aparelho. Descobrir e Buscar continuam funcionando sem conta.';

  @override
  String get profileUnnamedAccount => 'Sua conta';

  @override
  String get profileSignOut => 'Sair';

  @override
  String get signInWithGoogle => 'Entrar com o Google';

  @override
  String get signingInWithGoogle => 'Entrando com o Google';

  @override
  String get aboutTitle => 'Sobre';

  @override
  String get appName => 'Já vi este filme ?';

  @override
  String aboutVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get aboutTmdbTitle => 'Dados e imagens';

  @override
  String get aboutTmdbLogoSemantics => 'Logo do TMDB';

  @override
  String get aboutTmdbNotice =>
      'Este app usa o TMDB e as APIs do TMDB, mas não é endossado, certificado nem aprovado de outra forma pelo TMDB.';

  @override
  String get aboutJustWatchNotice =>
      'As informações de onde assistir são do JustWatch.';

  @override
  String get aboutPrivacyTitle => 'Privacidade';

  @override
  String get aboutPrivacySummary =>
      'O app não tem servidor próprio, e as buscas vão direto ao TMDB. A conta é opcional e só com o Google: com ela, a sua conta e os filmes e as séries que você marca ficam no Firebase, do Google. Os relatórios de erro só vão ao Google se você ligar o envio no Perfil. Não há anúncios nem analytics.';

  @override
  String get aboutPrivacyPolicyLink => 'Política de privacidade';

  @override
  String get aboutPrivacyPolicySubtitle => 'Abre no navegador';

  @override
  String get aboutPrivacyPolicySemantics =>
      'Política de privacidade. Abre no navegador';

  @override
  String get aboutPrivacyPolicyOpenFailed =>
      'Não foi possível abrir a política de privacidade.';

  @override
  String get aboutLicensesTitle => 'Licenças';

  @override
  String get aboutLicensesEntry => 'Licenças de código aberto';

  @override
  String get shelfMarkWatched => 'Já vi';

  @override
  String get shelfMarkWatchlist => 'Quero ver';

  @override
  String get shelfMarkFavorite => 'Favorito';

  @override
  String get shelfMarksLoading => 'Carregando suas marcas';

  @override
  String get shelfMarksLoadFailed => 'Não deu para carregar o que você marcou.';

  @override
  String get diaryRatingLabel => 'Sua nota';

  @override
  String diaryRatingValue(double stars) {
    final intl.NumberFormat starsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String starsString = starsNumberFormat.format(stars);

    return '$starsString de 5 estrelas';
  }

  @override
  String get diaryNoRating => 'Sem nota';

  @override
  String get diaryClearRating => 'Tirar nota';

  @override
  String get diaryDayLabel => 'Quando assistiu';

  @override
  String diaryChosenDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String diarySuggestedDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString (dia em que marcou)';
  }

  @override
  String get diaryChooseDay => 'Escolher quando assistiu';

  @override
  String get diaryClearDay => 'Tirar dia';

  @override
  String get commentLabel => 'Meu comentário';

  @override
  String get commentWrite => 'Escrever comentário';

  @override
  String get commentEdit => 'Editar comentário';

  @override
  String get commentHelp => 'Não aparece para outras pessoas no app.';

  @override
  String commentCounter(int count, int max) {
    return '$count de $max';
  }

  @override
  String commentTooLong(int max) {
    return 'Use até $max caracteres.';
  }

  @override
  String get commentDelete => 'Apagar';

  @override
  String get commentCancel => 'Cancelar';

  @override
  String get commentSave => 'Salvar';

  @override
  String get unwatchDialogTitle => 'Tirar de “Já vi”?';

  @override
  String get unwatchDialogBody =>
      'Sua nota, seu comentário e o dia em que assistiu também serão apagados.';

  @override
  String get unwatchDialogCancel => 'Cancelar';

  @override
  String get unwatchDialogConfirm => 'Tirar';

  @override
  String get signInSheetTitle => 'Entre para guardar seus filmes e séries';

  @override
  String get signInSheetBody =>
      'Com a conta Google, o que você marcar fica guardado e aparece em qualquer aparelho.';

  @override
  String get profileSigningOut => 'Saindo';

  @override
  String get profileDeleteAccount => 'Excluir conta';

  @override
  String get profileDeleteAccountHint =>
      'Apaga a conta e todos os filmes e séries marcados.';

  @override
  String get profileDeleteAccountRetry => 'Tentar excluir de novo';

  @override
  String get profileAccountDeleted => 'Sua conta foi excluída.';

  @override
  String get deleteAccountDialogTitle => 'Excluir a conta?';

  @override
  String get deleteAccountDialogBody =>
      'Vamos apagar os filmes e as séries que você marcou em Já vi, Quero ver e Favoritos, com as notas, os comentários e os dias em que assistiu, as suas listas e a sua conta no app. Não dá para desfazer. Para confirmar, escolha a sua conta Google de novo.';

  @override
  String get deleteAccountDialogCancel => 'Cancelar';

  @override
  String get profileDeletingAccount => 'Excluindo a conta';

  @override
  String get profileUnsyncedWarning =>
      'Parte do que você marcou ainda não foi guardada na sua conta. Se sair agora, essa parte se perde.';

  @override
  String get profileSignOutAnyway => 'Sair mesmo assim';

  @override
  String get profileStaySignedIn => 'Ficar na conta';

  @override
  String get shelfTabWatched => 'Já vi';

  @override
  String get shelfTabWatchlist => 'Quero ver';

  @override
  String get shelfTabFavorite => 'Favoritos';

  @override
  String get shelfLoading => 'Carregando sua Estante';

  @override
  String get shelfMoviesEmptyWatched =>
      'Nenhum filme visto ainda. Abra um filme e toque em “Já vi”.';

  @override
  String get shelfMoviesEmptyWatchlist =>
      'Nenhum filme para ver ainda. Abra um filme e toque em “Quero ver”.';

  @override
  String get shelfMoviesEmptyFavorite =>
      'Nenhum filme favorito ainda. Abra um filme e toque em “Favorito”.';

  @override
  String get shelfSeriesEmptyWatched =>
      'Nenhuma série vista ainda. Abra uma série e toque em “Já vi”.';

  @override
  String get shelfSeriesEmptyWatchlist =>
      'Nenhuma série para ver ainda. Abra uma série e toque em “Quero ver”.';

  @override
  String get shelfSeriesEmptyFavorite =>
      'Nenhuma série favorita ainda. Abra uma série e toque em “Favorito”.';

  @override
  String get shelfDiscoverMovies => 'Descobrir filmes';

  @override
  String get shelfGoToDiscover => 'Ir para o Descobrir';

  @override
  String get shelfMovieCopyUpdating => 'Atualizando dados do filme';

  @override
  String get shelfSeriesCopyUpdating => 'Atualizando dados da série';

  @override
  String get shelfUpdateFailed => 'Não deu para atualizar a Estante.';

  @override
  String get shelfSignInBody =>
      'Entre para guardar os filmes e as séries que você viu, quer ver e mais gosta.';

  @override
  String shelfMoviesCapped(int count) {
    return 'Mostrando os $count filmes mais recentes.';
  }

  @override
  String shelfSeriesCapped(int count) {
    return 'Mostrando as $count séries mais recentes.';
  }

  @override
  String get shelfSignOutFailed =>
      'Não deu para sair da conta. Tente de novo no Perfil.';

  @override
  String get shelfGoToProfile => 'Ir para o Perfil';

  @override
  String get shelfTabLists => 'Listas';

  @override
  String get listsLoading => 'Carregando suas listas';

  @override
  String get listsEmpty => 'Nenhuma lista ainda.';

  @override
  String get listsCreateAction => 'Criar lista';

  @override
  String get listsNew => 'Nova lista';

  @override
  String listsAtLimit(int count) {
    return 'Você chegou ao limite de $count listas.';
  }

  @override
  String listsOptions(String name) {
    return 'Opções da lista $name';
  }

  @override
  String get listsRename => 'Renomear';

  @override
  String get listsDelete => 'Apagar';

  @override
  String get listsRenameTitle => 'Renomear lista';

  @override
  String get listsNameLabel => 'Nome da lista';

  @override
  String listsNameCounter(int length, int max) {
    return '$length/$max';
  }

  @override
  String get listsNameEmpty => 'Dê um nome à lista.';

  @override
  String listsNameTooLong(int max) {
    return 'Use até $max caracteres. Emojis contam 2.';
  }

  @override
  String get listsNameControl => 'Escreva o nome numa linha só.';

  @override
  String get listsCreate => 'Criar';

  @override
  String get listsSave => 'Salvar';

  @override
  String get listsCancel => 'Cancelar';

  @override
  String listsDeleteTitle(String name) {
    return 'Apagar a lista $name?';
  }

  @override
  String get listsDeleteBody =>
      'Só esta lista é apagada. O que você marcou em Já vi, Quero ver e Favoritos continua guardado, e as outras listas também.';

  @override
  String get listsDeleted => 'Lista apagada.';

  @override
  String listsDeleting(String name) {
    return 'Apagando a lista $name';
  }

  @override
  String get listEmpty =>
      'Nenhum filme nesta lista. Abra um filme e toque em “Adicionar à lista”.';

  @override
  String get listGone => 'Esta lista foi apagada.';

  @override
  String get listBackToLists => 'Voltar para as listas';

  @override
  String get listRemoveHint => 'Para tirar um filme, segure o dedo no pôster.';

  @override
  String get listRemoveMovie => 'Tirar da lista';

  @override
  String get listMovieRemoved => 'Filme tirado da lista.';

  @override
  String get listUndo => 'Desfazer';

  @override
  String get addToListAction => 'Adicionar à lista';

  @override
  String get addToListInLists => 'Nas suas listas';

  @override
  String get addToListNone => 'Você ainda não tem listas.';

  @override
  String get listSignedOut =>
      'Você saiu da conta. Suas listas voltam quando você entrar.';

  @override
  String get crashReportsTitle => 'Enviar relatórios de erro';

  @override
  String get crashReportsDescription =>
      'Se o app falhar, ele envia ao Firebase Crashlytics, do Google, a mensagem do erro e dados do aparelho, como o modelo e a versão do Android, que o Google pode processar fora do Brasil. Não vão nome, e-mail nem os filmes e as séries marcados. Mais detalhes na política de privacidade, em Sobre o app.';

  @override
  String get crashReportsSaveFailed => 'Não foi possível salvar a sua escolha.';

  @override
  String get genresAll => 'Todos os gêneros';

  @override
  String get filterCountry => 'País';

  @override
  String get filterCountryAny => 'Qualquer país';

  @override
  String get filterRating => 'Nota';

  @override
  String get filterRatingAny => 'Qualquer nota';

  @override
  String filterRatingAtLeast(int value) {
    return 'Nota $value ou mais';
  }

  @override
  String get filterGenre => 'Gênero';

  @override
  String get filterGenreAny => 'Qualquer gênero';

  @override
  String get filterRuntime => 'Duração';

  @override
  String get filterRuntimeAny => 'Qualquer duração';

  @override
  String get filterRuntimeUpTo90 => 'Até 1h30';

  @override
  String get filterRuntimeUpTo120 => 'Até 2 horas';

  @override
  String get filterRuntimeOver120 => 'Mais de 2 horas';

  @override
  String get tonightTitle => 'O que ver hoje?';

  @override
  String get tonightOpen => 'Ver detalhes';

  @override
  String get tonightAgain => 'Sortear outro';

  @override
  String get tonightLoading => 'Sorteando';

  @override
  String get tonightEmpty => 'Nada novo com essas escolhas.';

  @override
  String get filterNoAnimation => 'Sem desenhos';

  @override
  String get filterMore => 'Mais filtros';

  @override
  String get filterDecade => 'Década';

  @override
  String get filterDecadeAny => 'Qualquer década';

  @override
  String filterDecadeOf(int year) {
    return 'Anos $year';
  }

  @override
  String filterDecadeBefore(int year) {
    return 'Antes de $year';
  }

  @override
  String get filterAge => 'Classificação';

  @override
  String get filterAgeAny => 'Qualquer classificação';

  @override
  String filterAgeUpTo(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Até $years anos',
      zero: 'Livre',
    );
    return '$_temp0';
  }

  @override
  String get filterTheme => 'Tema';

  @override
  String get filterThemeAny => 'Qualquer tema';

  @override
  String get filterStudio => 'Estúdio';

  @override
  String get filterStudioAny => 'Qualquer estúdio';

  @override
  String get filterNetwork => 'Emissora';

  @override
  String get filterNetworkAny => 'Qualquer emissora';

  @override
  String get themeAnime => 'Anime';

  @override
  String get themeTrueStory => 'Fatos reais';

  @override
  String get themeBook => 'Baseado em livro';

  @override
  String get themeBiography => 'Biografia';

  @override
  String get themeWedding => 'Casamento';

  @override
  String get themeDinosaurs => 'Dinossauros';

  @override
  String get themeHighSchool => 'Escola';

  @override
  String get themeSpace => 'Espaço';

  @override
  String get themeSports => 'Esporte';

  @override
  String get themeDystopia => 'Futuro sombrio';

  @override
  String get themeMagic => 'Magia';

  @override
  String get themeMusical => 'Musical';

  @override
  String get themeChristmas => 'Natal';

  @override
  String get themePirates => 'Piratas';

  @override
  String get themeRobots => 'Robôs';

  @override
  String get themeHeist => 'Roubos e golpes';

  @override
  String get themeSerialKiller => 'Serial killer';

  @override
  String get themeSuperheroes => 'Super-heróis';

  @override
  String get themeVampires => 'Vampiros';

  @override
  String get themeTimeTravel => 'Viagem no tempo';

  @override
  String get themeZombies => 'Zumbis';

  @override
  String get filterClear => 'Limpar filtros';

  @override
  String get streamingsTitle => 'Meus streamings';

  @override
  String get streamingsTurnOff => 'Desligar “Meus streamings”';

  @override
  String get streamingsIntro =>
      'Marque os serviços que você assina. Na Buscar e no sorteio, o filtro “Meus streamings” mostra só o que eles têm por assinatura ou de graça.';

  @override
  String get streamingsLoading => 'Carregando os serviços';

  @override
  String get streamingsEmpty => 'Nenhum serviço por aqui agora.';

  @override
  String get streamingsSaveFailed => 'Não foi possível salvar a sua escolha.';

  @override
  String get streamingsDone => 'Pronto';

  @override
  String get exploreMoviesEmpty => 'Nenhum filme com esses filtros.';

  @override
  String get exploreSeriesEmpty => 'Nenhuma série com esses filtros.';

  @override
  String get countryBrazil => 'Brasil';

  @override
  String get countryGermany => 'Alemanha';

  @override
  String get countryArgentina => 'Argentina';

  @override
  String get countrySouthKorea => 'Coreia do Sul';

  @override
  String get countrySpain => 'Espanha';

  @override
  String get countryUnitedStates => 'Estados Unidos';

  @override
  String get countryFrance => 'França';

  @override
  String get countryIndia => 'Índia';

  @override
  String get countryItaly => 'Itália';

  @override
  String get countryJapan => 'Japão';

  @override
  String get countryMexico => 'México';

  @override
  String get countryPortugal => 'Portugal';

  @override
  String get countryUnitedKingdom => 'Reino Unido';

  @override
  String get countryTurkey => 'Turquia';

  @override
  String get myRatingFilterOff => 'Com ou sem nota';

  @override
  String get myRatingFive => '5 estrelas';

  @override
  String get myRatingAny => 'Só os que têm nota';

  @override
  String get shelfMoviesEmptyRated => 'Nenhum filme com essa nota.';

  @override
  String get shelfSeriesEmptyRated => 'Nenhuma série com essa nota.';

  @override
  String myRatingAtLeast(int stars) {
    return '$stars estrelas ou mais';
  }

  @override
  String shelfRatedCapped(int count) {
    return 'Mostrando $count, da maior nota para a menor.';
  }
}
