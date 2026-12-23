import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// Rótulo da aba Descobrir na barra de navegação e título da tela dela
  ///
  /// In pt, this message translates to:
  /// **'Descobrir'**
  String get tabDiscover;

  /// Rótulo da aba Buscar e título da tela dela
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get tabSearch;

  /// Rótulo curto da aba da estante; precisa caber na barra com fonte 1.3x
  ///
  /// In pt, this message translates to:
  /// **'Estante'**
  String get tabShelf;

  /// Rótulo da aba Perfil e título da tela dela
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get tabProfile;

  /// Título da tela da estante
  ///
  /// In pt, this message translates to:
  /// **'Minha estante'**
  String get shelfTitle;

  /// Título da tela de rota desconhecida
  ///
  /// In pt, this message translates to:
  /// **'Página não encontrada'**
  String get notFoundTitle;

  /// Botão da tela de rota desconhecida que leva à aba Descobrir
  ///
  /// In pt, this message translates to:
  /// **'Ir para Descobrir'**
  String get notFoundGoHome;

  /// Título da tela Descobrir; separado de tabDiscover para que encurtar o rótulo da aba não mude o título
  ///
  /// In pt, this message translates to:
  /// **'Descobrir'**
  String get discoverTitle;

  /// Anúncio do leitor de tela enquanto uma grade de filmes (Descobrir, Buscar) carrega
  ///
  /// In pt, this message translates to:
  /// **'Carregando filmes'**
  String get moviesLoading;

  /// Estado vazio da categoria escolhida, que vem do TMDB e não do usuário
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme por aqui agora.'**
  String get discoverEmpty;

  /// Opção do seletor no topo do Descobrir e da Buscar (decisão 026)
  ///
  /// In pt, this message translates to:
  /// **'Filmes'**
  String get mediaKindMovies;

  /// Opção do seletor no topo do Descobrir e da Buscar (decisão 026)
  ///
  /// In pt, this message translates to:
  /// **'Séries'**
  String get mediaKindSeries;

  /// Anúncio do leitor de tela enquanto uma grade de séries carrega
  ///
  /// In pt, this message translates to:
  /// **'Carregando séries'**
  String get seriesLoading;

  /// Anúncio do leitor de tela enquanto os detalhes da série carregam
  ///
  /// In pt, this message translates to:
  /// **'Carregando a série'**
  String get seriesDetailsLoading;

  /// Detalhes de uma série que o TMDB não tem (404) ou endereço com id inválido
  ///
  /// In pt, this message translates to:
  /// **'Série não encontrada.'**
  String get seriesNotFound;

  /// Número de temporadas da série, no cabeçalho dos detalhes
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 temporada} other{{count} temporadas}}'**
  String seasonCount(int count);

  /// Rótulo de acessibilidade do pôster quando o TMDB não manda nome nenhum
  ///
  /// In pt, this message translates to:
  /// **'Série sem título'**
  String get seriesUntitled;

  /// Estado vazio da categoria de séries escolhida, que vem do TMDB e não do usuário
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma série por aqui agora.'**
  String get discoverSeriesEmpty;

  /// Categoria da Descobrir: séries com episódio nos próximos 7 dias
  ///
  /// In pt, this message translates to:
  /// **'No ar'**
  String get categoryOnTheAir;

  /// Título da tela Buscar; separado de tabSearch para que encurtar o rótulo da aba não mude o título
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get searchTitle;

  /// Rótulo visível do campo de busca com Filmes escolhido
  ///
  /// In pt, this message translates to:
  /// **'Filme, ator ou diretor'**
  String get searchFieldLabel;

  /// Rótulo visível do campo de busca com Séries escolhido
  ///
  /// In pt, this message translates to:
  /// **'Série, ator ou diretor'**
  String get searchSeriesFieldLabel;

  /// Tooltip e rótulo do leitor de tela do botão que apaga o termo digitado
  ///
  /// In pt, this message translates to:
  /// **'Limpar busca'**
  String get searchClear;

  /// Estado inicial da Buscar, sem termo ou com termo curto demais
  ///
  /// In pt, this message translates to:
  /// **'Busque pelo título, em português ou no original, ou pelo nome de um ator ou diretor.'**
  String get searchIdle;

  /// Faixa de atores e diretores acima dos títulos da busca
  ///
  /// In pt, this message translates to:
  /// **'Pessoas'**
  String get searchPeopleTitle;

  /// Faixa no inicial da Buscar com os atores mais procurados da semana
  ///
  /// In pt, this message translates to:
  /// **'Atores em alta'**
  String get trendingPeopleTitle;

  /// Busca sem títulos, mas com pessoas
  ///
  /// In pt, this message translates to:
  /// **'Nenhum título com esse nome. Toque numa pessoa acima para ver os trabalhos dela.'**
  String get searchOnlyPeople;

  /// Cabeçalho dos detalhes da série com episódio marcado
  ///
  /// In pt, this message translates to:
  /// **'Próximo episódio: {date} (temporada {season}, episódio {number})'**
  String seriesNextEpisode(DateTime date, int season, int number);

  /// Como seriesNextEpisode, para um episódio fora das temporadas
  ///
  /// In pt, this message translates to:
  /// **'Próximo episódio: {date} (especial)'**
  String seriesNextSpecial(DateTime date);

  /// Série que continua, sem episódio marcado
  ///
  /// In pt, this message translates to:
  /// **'Próximo episódio ainda sem data'**
  String get seriesNextUnknown;

  /// Série que acabou
  ///
  /// In pt, this message translates to:
  /// **'Série encerrada'**
  String get seriesEnded;

  /// Série que foi cancelada
  ///
  /// In pt, this message translates to:
  /// **'Série cancelada'**
  String get seriesCanceled;

  /// Estado vazio da Buscar, com o termo digitado e uma sugestão
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme encontrado para “{query}”. Confira a grafia ou tente o título original.'**
  String searchEmpty(String query);

  /// Estado vazio da Buscar com Séries escolhido, com o termo digitado e uma sugestão
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma série encontrada para “{query}”. Confira a grafia ou tente o título original.'**
  String searchSeriesEmpty(String query);

  /// Um termo espera o fim de um 429 do TMDB sem lista para mostrar (troca entre Filmes e Séries, ou termo apagado e redigitado); não há botão, porque a busca abre sozinha no fim
  ///
  /// In pt, this message translates to:
  /// **'Muitos pedidos em pouco tempo. A busca continua sozinha daqui a pouco.'**
  String get searchWaiting;

  /// Aviso quando o termo passa do tamanho máximo e não é buscado
  ///
  /// In pt, this message translates to:
  /// **'Use até {max} caracteres na busca.'**
  String searchTooLong(int max);

  /// Categoria da Descobrir: filmes ou séries em alta na semana no TMDB (decisão 027)
  ///
  /// In pt, this message translates to:
  /// **'Em alta'**
  String get categoryTrending;

  /// Categoria da Descobrir: filmes nos cinemas do Brasil agora
  ///
  /// In pt, this message translates to:
  /// **'Em cartaz'**
  String get categoryNowPlaying;

  /// Categoria da Descobrir: filmes que vão estrear nos cinemas do Brasil
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get categoryUpcoming;

  /// Categoria da Descobrir: filmes ou séries com as maiores notas no TMDB; curto para os quatro chips caberem numa linha
  ///
  /// In pt, this message translates to:
  /// **'Melhores'**
  String get categoryTopRated;

  /// Rodapé da grade quando a próxima página falha; os itens já carregados continuam
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar mais.'**
  String get loadMoreFailed;

  /// Botão que repete a última ação que falhou
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get retry;

  /// Botão desabilitado enquanto corre a espera pedida pelo TMDB depois de um limite de requisições (429)
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo em {seconds} s'**
  String retryIn(int seconds);

  /// O mesmo que retryIn, para o leitor de tela, que leria o "s" como letra
  ///
  /// In pt, this message translates to:
  /// **'{seconds, plural, =1{Tentar de novo em 1 segundo} other{Tentar de novo em {seconds} segundos}}'**
  String retryInSemantics(int seconds);

  /// Erro de rede, DNS, TLS ou tempo esgotado
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a internet. Confira sua rede.'**
  String get failureNetwork;

  /// Erro 429 do TMDB ou excesso de tentativas no login (too-many-requests)
  ///
  /// In pt, this message translates to:
  /// **'Muitos pedidos em pouco tempo. Espere um pouco.'**
  String get failureRateLimit;

  /// Login recusado porque a conta foi desativada no Firebase (user-disabled)
  ///
  /// In pt, this message translates to:
  /// **'Esta conta foi desativada.'**
  String get failureAccountDisabled;

  /// Ação sensível, como excluir a conta, que pede login recente (requires-recent-login)
  ///
  /// In pt, this message translates to:
  /// **'Por segurança, entre de novo com o Google para continuar.'**
  String get failureRecentLoginRequired;

  /// Na reautenticação para excluir a conta, a pessoa escolheu outra conta Google (user-mismatch)
  ///
  /// In pt, this message translates to:
  /// **'Essa não é a conta que está no app. Escolha a mesma conta Google para confirmar.'**
  String get failureAccountMismatch;

  /// Ação que precisa de conta, como marcar um filme, sem ninguém logado
  ///
  /// In pt, this message translates to:
  /// **'Entre com o Google para guardar seus filmes e séries.'**
  String get failureSignInRequired;

  /// Criar lista com a conta já no teto de listas (decisão 019)
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao limite de 50 listas. Apague uma para criar outra.'**
  String get failureListLimit;

  /// Pôr um filme numa lista que já tem o teto de filmes (decisão 019)
  ///
  /// In pt, this message translates to:
  /// **'Esta lista chegou ao limite de 200 filmes.'**
  String get failureListFull;

  /// Qualquer outra falha do TMDB (401, 404, 5xx, resposta inesperada) ou da conta. Neutra: não cita o TMDB
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado. Tente de novo em instantes.'**
  String get failureGeneric;

  /// Rótulo de acessibilidade do pôster quando o TMDB não manda título nenhum
  ///
  /// In pt, this message translates to:
  /// **'Filme sem título'**
  String get movieUntitled;

  /// Duração do filme com horas e minutos, nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'{hours} h {minutes} min'**
  String runtimeHoursMinutes(int hours, int minutes);

  /// Duração do filme em horas exatas, nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'{hours} h'**
  String runtimeHours(int hours);

  /// Duração do filme abaixo de uma hora, nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String runtimeMinutes(int minutes);

  /// Nota do TMDB (0 a 10) com uma casa decimal, ao lado da estrela nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'{value}'**
  String rating(double value);

  /// A nota para o leitor de tela, com a escala
  ///
  /// In pt, this message translates to:
  /// **'Nota {value} de 10'**
  String ratingSemantics(double value);

  /// Data de lançamento no formato curto do idioma (dd/MM/aaaa no pt-BR)
  ///
  /// In pt, this message translates to:
  /// **'{date}'**
  String releaseDate(DateTime date);

  /// Classificação indicativa do Brasil, no cabeçalho dos detalhes; 0 é o Livre
  ///
  /// In pt, this message translates to:
  /// **'{age, plural, =0{Livre para todos} other{A partir de {age} anos}}'**
  String ageRating(int age);

  /// Rótulo do leitor de tela da classificação indicativa, nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'Classificação indicativa: {age, plural, =0{livre para todos} other{a partir de {age} anos}}'**
  String ageRatingSemantics(int age);

  /// Anúncio do leitor de tela enquanto os detalhes do filme carregam
  ///
  /// In pt, this message translates to:
  /// **'Carregando o filme'**
  String get movieDetailsLoading;

  /// Detalhes de um filme que o TMDB não tem (404) ou endereço com id inválido
  ///
  /// In pt, this message translates to:
  /// **'Filme não encontrado.'**
  String get movieNotFound;

  /// Título da seção de sinopse nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'Sinopse'**
  String get detailsOverviewTitle;

  /// Quando o filme ou a série não tem sinopse em pt-BR nem no idioma original
  ///
  /// In pt, this message translates to:
  /// **'Sinopse não disponível.'**
  String get detailsNoOverview;

  /// Título da seção dos serviços em que o filme ou a série está disponível no Brasil
  ///
  /// In pt, this message translates to:
  /// **'Onde assistir'**
  String get detailsWatchTitle;

  /// Grupo dos serviços que incluem o título na assinatura
  ///
  /// In pt, this message translates to:
  /// **'Na assinatura'**
  String get watchSubscription;

  /// Grupo dos serviços que mostram o título de graça, com ou sem anúncios
  ///
  /// In pt, this message translates to:
  /// **'De graça'**
  String get watchFree;

  /// Grupo dos serviços que alugam ou vendem o título
  ///
  /// In pt, this message translates to:
  /// **'Alugar ou comprar'**
  String get watchRentOrBuy;

  /// O leitor de tela lê o grupo e os serviços dele num nó só
  ///
  /// In pt, this message translates to:
  /// **'{group}: {providers}'**
  String watchGroupSemantics(String group, String providers);

  /// Crédito ao JustWatch, exigido pelo TMDB para mostrar onde assistir
  ///
  /// In pt, this message translates to:
  /// **'Fonte: JustWatch'**
  String get watchSource;

  /// Título da seção de elenco nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'Elenco'**
  String get detailsCastTitle;

  /// Rótulo de acessibilidade do pôster no cabeçalho dos detalhes
  ///
  /// In pt, this message translates to:
  /// **'Pôster de {title}'**
  String detailsPosterOf(String title);

  /// O leitor de tela lê a pessoa do elenco e o personagem num nó só
  ///
  /// In pt, this message translates to:
  /// **'{name}, {character}'**
  String castMemberSemantics(String name, String character);

  /// Anúncio do leitor de tela enquanto a página de uma pessoa do elenco carrega
  ///
  /// In pt, this message translates to:
  /// **'Carregando a página da pessoa'**
  String get personLoading;

  /// Página de uma pessoa que o TMDB não tem (404) ou endereço com id inválido
  ///
  /// In pt, this message translates to:
  /// **'Pessoa não encontrada.'**
  String get personNotFound;

  /// No lugar do nome quando o TMDB não manda nenhum
  ///
  /// In pt, this message translates to:
  /// **'Pessoa sem nome'**
  String get personUnnamed;

  /// Rótulo de acessibilidade da foto na página da pessoa
  ///
  /// In pt, this message translates to:
  /// **'Foto de {name}'**
  String personPhotoOf(String name);

  /// Título da seção de biografia na página da pessoa
  ///
  /// In pt, this message translates to:
  /// **'Biografia'**
  String get personBiographyTitle;

  /// Página da pessoa sem nenhum título
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme ou série para mostrar.'**
  String get personNoTitles;

  /// Botão que mostra inteiro um texto recolhido
  ///
  /// In pt, this message translates to:
  /// **'Ler mais'**
  String get readMore;

  /// Botão que volta a recolher um texto aberto
  ///
  /// In pt, this message translates to:
  /// **'Ler menos'**
  String get readLess;

  /// Título da seção de trailers nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'Trailers'**
  String get detailsTrailersTitle;

  /// Título da seção com as temporadas, nos detalhes da série
  ///
  /// In pt, this message translates to:
  /// **'Temporadas'**
  String get detailsSeasonsTitle;

  /// Nome da temporada quando o TMDB não manda nenhum
  ///
  /// In pt, this message translates to:
  /// **'Temporada {number}'**
  String seasonName(int number);

  /// Nome da temporada 0 do TMDB quando ele não manda nenhum
  ///
  /// In pt, this message translates to:
  /// **'Especiais'**
  String get seasonSpecials;

  /// Número de episódios, abaixo do nome da temporada
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 episódio} other{{count} episódios}}'**
  String episodeCount(int count);

  /// O leitor de tela lê a temporada e o número de episódios num nó só
  ///
  /// In pt, this message translates to:
  /// **'{name}, {episodes}'**
  String seasonSemantics(String name, String episodes);

  /// Anúncio do leitor de tela enquanto a temporada carrega
  ///
  /// In pt, this message translates to:
  /// **'Carregando os episódios'**
  String get seasonLoading;

  /// Temporada que o TMDB não tem (404) ou endereço inválido
  ///
  /// In pt, this message translates to:
  /// **'Temporada não encontrada.'**
  String get seasonNotFound;

  /// Temporada sem episódios no TMDB
  ///
  /// In pt, this message translates to:
  /// **'Nenhum episódio para mostrar.'**
  String get seasonNoEpisodes;

  /// Número e nome do episódio, na lista da temporada
  ///
  /// In pt, this message translates to:
  /// **'{number}. {name}'**
  String episodeTitle(int number, String name);

  /// Episódio sem nome próprio. É igual ao nome genérico que o TMDB manda em português
  ///
  /// In pt, this message translates to:
  /// **'Episódio {number}'**
  String episodeUnnamed(int number);

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Ação'**
  String get genreAction;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Animação'**
  String get genreAnimation;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Aventura'**
  String get genreAdventure;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Comédia'**
  String get genreComedy;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Crime'**
  String get genreCrime;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Documentário'**
  String get genreDocumentary;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Drama'**
  String get genreDrama;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Família'**
  String get genreFamily;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Fantasia'**
  String get genreFantasy;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Faroeste'**
  String get genreWestern;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Ficção científica'**
  String get genreScienceFiction;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Guerra'**
  String get genreWar;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'História'**
  String get genreHistory;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Mistério'**
  String get genreMystery;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Música'**
  String get genreMusic;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Romance'**
  String get genreRomance;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Suspense'**
  String get genreThriller;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Terror'**
  String get genreHorror;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Ação e aventura'**
  String get genreActionAdventure;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Ficção e fantasia'**
  String get genreSciFiFantasy;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Guerra e política'**
  String get genreWarPolitics;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Infantil'**
  String get genreKids;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Notícias'**
  String get genreNews;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Novela'**
  String get genreSoap;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Entrevistas'**
  String get genreTalk;

  /// Gênero, na lista da Buscar e no título da grade
  ///
  /// In pt, this message translates to:
  /// **'Reality show'**
  String get genreReality;

  /// Título da lista de gêneros, abaixo do convite a buscar
  ///
  /// In pt, this message translates to:
  /// **'Ou escolha um gênero'**
  String get genresTitle;

  /// Título da seção com todos os filmes da coleção, nos detalhes do filme
  ///
  /// In pt, this message translates to:
  /// **'A saga completa'**
  String get detailsSagaTitle;

  /// Anúncio do leitor de tela enquanto a seção da saga carrega
  ///
  /// In pt, this message translates to:
  /// **'Carregando a saga'**
  String get sagaLoading;

  /// Na saga, no lugar do ano, marca o filme que já está aberto
  ///
  /// In pt, this message translates to:
  /// **'Este filme'**
  String get sagaCurrentMovie;

  /// Na saga, no lugar do ano, o filme sem data de lançamento
  ///
  /// In pt, this message translates to:
  /// **'Sem data'**
  String get sagaNoDate;

  /// O leitor de tela lê o filme da saga e o ano (ou 'Este filme') num nó só
  ///
  /// In pt, this message translates to:
  /// **'{title}, {note}'**
  String sagaMovieSemantics(String title, String note);

  /// Título da seção de filmes ou séries recomendados nos detalhes
  ///
  /// In pt, this message translates to:
  /// **'Recomendados'**
  String get detailsRecommendedTitle;

  /// Seção com as fotos do filme ou da série
  ///
  /// In pt, this message translates to:
  /// **'Fotos'**
  String get detailsPhotosTitle;

  /// Título da foto em tela cheia e rótulo dela no leitor de tela
  ///
  /// In pt, this message translates to:
  /// **'Foto {number} de {count}'**
  String photoOf(int number, int count);

  /// Botão da foto em tela cheia
  ///
  /// In pt, this message translates to:
  /// **'Foto anterior'**
  String get photoPrevious;

  /// Botão da foto em tela cheia
  ///
  /// In pt, this message translates to:
  /// **'Próxima foto'**
  String get photoNext;

  /// Tipo de vídeo: trailer completo
  ///
  /// In pt, this message translates to:
  /// **'Trailer'**
  String get trailerKindTrailer;

  /// Tipo de vídeo: teaser, mais curto que o trailer
  ///
  /// In pt, this message translates to:
  /// **'Teaser'**
  String get trailerKindTeaser;

  /// Linha abaixo do nome do trailer: o tipo e onde ele abre
  ///
  /// In pt, this message translates to:
  /// **'{kind} · YouTube'**
  String trailerSubtitle(String kind);

  /// O leitor de tela lê o trailer como link que sai do app
  ///
  /// In pt, this message translates to:
  /// **'{name}, {kind}. Abre no YouTube'**
  String trailerSemantics(String name, String kind);

  /// Leitor de tela no trailer sem nome: o tipo já faz as vezes do nome
  ///
  /// In pt, this message translates to:
  /// **'{kind}. Abre no YouTube'**
  String trailerUnnamedSemantics(String kind);

  /// Aviso quando nenhum app do aparelho abre o trailer
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o trailer.'**
  String get trailerOpenFailed;

  /// Entrada do Perfil que abre a tela Sobre
  ///
  /// In pt, this message translates to:
  /// **'Sobre o app'**
  String get profileAboutEntry;

  /// Anúncio do leitor de tela enquanto o Perfil espera o estado da conta
  ///
  /// In pt, this message translates to:
  /// **'Carregando a conta'**
  String get profileAccountLoading;

  /// Título do Perfil sem conta, acima do botão Entrar com o Google
  ///
  /// In pt, this message translates to:
  /// **'Entre para guardar seus filmes e séries'**
  String get profileSignedOutTitle;

  /// Texto de apoio do Perfil sem conta: o que a conta guarda e que o login é opcional
  ///
  /// In pt, this message translates to:
  /// **'Com a conta, o que você já viu, quer ver e favoritou fica guardado e aparece em qualquer aparelho. Descobrir e Buscar continuam funcionando sem conta.'**
  String get profileSignedOutBody;

  /// Nome mostrado no Perfil quando a conta Google não tem nome público
  ///
  /// In pt, this message translates to:
  /// **'Sua conta'**
  String get profileUnnamedAccount;

  /// Botão do Perfil que encerra a sessão da conta
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get profileSignOut;

  /// Texto do botão de login, traduzido de "Sign in with Google" como as diretrizes de marca do Google permitem
  ///
  /// In pt, this message translates to:
  /// **'Entrar com o Google'**
  String get signInWithGoogle;

  /// Rótulo do leitor de tela para o botão de login enquanto o seletor de contas está aberto
  ///
  /// In pt, this message translates to:
  /// **'Entrando com o Google'**
  String get signingInWithGoogle;

  /// Título da tela Sobre
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get aboutTitle;

  /// Nome do app, a marca mais destacada da tela Sobre
  ///
  /// In pt, this message translates to:
  /// **'Já vi este filme ?'**
  String get appName;

  /// Versão do app na tela Sobre
  ///
  /// In pt, this message translates to:
  /// **'Versão {version}'**
  String aboutVersion(String version);

  /// Título da seção de atribuição ao TMDB
  ///
  /// In pt, this message translates to:
  /// **'Dados e imagens'**
  String get aboutTmdbTitle;

  /// Texto alternativo do logo do TMDB
  ///
  /// In pt, this message translates to:
  /// **'Logo do TMDB'**
  String get aboutTmdbLogoSemantics;

  /// Tradução do aviso de não endosso exigido pelos termos do TMDB; o original em inglês fica fora do ARB
  ///
  /// In pt, this message translates to:
  /// **'Este app usa o TMDB e as APIs do TMDB, mas não é endossado, certificado nem aprovado de outra forma pelo TMDB.'**
  String get aboutTmdbNotice;

  /// Crédito ao JustWatch na tela Sobre, exigido pelo TMDB
  ///
  /// In pt, this message translates to:
  /// **'As informações de onde assistir são do JustWatch.'**
  String get aboutJustWatchNotice;

  /// Título da seção de privacidade da tela Sobre
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get aboutPrivacyTitle;

  /// Resumo da política de privacidade; acompanha a versão publicada (decisão 006)
  ///
  /// In pt, this message translates to:
  /// **'O app não tem servidor próprio, e as buscas vão direto ao TMDB. A conta é opcional e só com o Google: com ela, a sua conta e os filmes e as séries que você marca ficam no Firebase, do Google. Os relatórios de erro só vão ao Google se você ligar o envio no Perfil. Não há anúncios nem analytics.'**
  String get aboutPrivacySummary;

  /// Link que abre a política publicada no GitHub Pages
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get aboutPrivacyPolicyLink;

  /// Aviso abaixo do link da política de que ele sai do app
  ///
  /// In pt, this message translates to:
  /// **'Abre no navegador'**
  String get aboutPrivacyPolicySubtitle;

  /// O leitor de tela lê o link da política como link que sai do app
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade. Abre no navegador'**
  String get aboutPrivacyPolicySemantics;

  /// Aviso quando nenhum app do aparelho abre a política
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a política de privacidade.'**
  String get aboutPrivacyPolicyOpenFailed;

  /// Título da seção de licenças da tela Sobre
  ///
  /// In pt, this message translates to:
  /// **'Licenças'**
  String get aboutLicensesTitle;

  /// Entrada que abre a página de licenças do Flutter
  ///
  /// In pt, this message translates to:
  /// **'Licenças de código aberto'**
  String get aboutLicensesEntry;

  /// Marca de filme já assistido, nos Detalhes
  ///
  /// In pt, this message translates to:
  /// **'Já vi'**
  String get shelfMarkWatched;

  /// Marca de filme que a pessoa quer assistir, nos Detalhes
  ///
  /// In pt, this message translates to:
  /// **'Quero ver'**
  String get shelfMarkWatchlist;

  /// Marca de filme favorito, nos Detalhes
  ///
  /// In pt, this message translates to:
  /// **'Favorito'**
  String get shelfMarkFavorite;

  /// Anúncio do leitor de tela enquanto as marcas do filme carregam nos Detalhes
  ///
  /// In pt, this message translates to:
  /// **'Carregando suas marcas'**
  String get shelfMarksLoading;

  /// Erro ao ler as marcas do filme nos Detalhes, ao lado do Tentar de novo
  ///
  /// In pt, this message translates to:
  /// **'Não deu para carregar o que você marcou.'**
  String get shelfMarksLoadFailed;

  /// Rótulo das estrelas da nota pessoal, nos Detalhes do filme assistido
  ///
  /// In pt, this message translates to:
  /// **'Sua nota'**
  String get diaryRatingLabel;

  /// Nota pessoal para o leitor de tela, em meias estrelas ("3,5 de 5 estrelas")
  ///
  /// In pt, this message translates to:
  /// **'{stars} de 5 estrelas'**
  String diaryRatingValue(double stars);

  /// Valor do leitor de tela para as estrelas sem nota pessoal
  ///
  /// In pt, this message translates to:
  /// **'Sem nota'**
  String get diaryNoRating;

  /// Botão que apaga a nota pessoal, ao lado das estrelas
  ///
  /// In pt, this message translates to:
  /// **'Tirar nota'**
  String get diaryClearRating;

  /// Rótulo do dia em que a pessoa assistiu ao filme, nos Detalhes
  ///
  /// In pt, this message translates to:
  /// **'Quando assistiu'**
  String get diaryDayLabel;

  /// Dia escolhido em que a pessoa assistiu, no formato curto (dd/MM/aaaa no pt-BR)
  ///
  /// In pt, this message translates to:
  /// **'{date}'**
  String diaryChosenDay(DateTime date);

  /// Sugestão do dia em que assistiu quando a pessoa não escolheu: o dia em que marcou como assistido
  ///
  /// In pt, this message translates to:
  /// **'{date} (dia em que marcou)'**
  String diarySuggestedDay(DateTime date);

  /// Dica do leitor de tela e tooltip do botão que abre o seletor do dia em que assistiu
  ///
  /// In pt, this message translates to:
  /// **'Escolher quando assistiu'**
  String get diaryChooseDay;

  /// Botão que apaga o dia escolhido em que a pessoa assistiu
  ///
  /// In pt, this message translates to:
  /// **'Tirar dia'**
  String get diaryClearDay;

  /// Título do comentário nos Detalhes e rótulo do campo no diálogo
  ///
  /// In pt, this message translates to:
  /// **'Meu comentário'**
  String get commentLabel;

  /// Botão que abre o diálogo do comentário, sem comentário; também é o título dele
  ///
  /// In pt, this message translates to:
  /// **'Escrever comentário'**
  String get commentWrite;

  /// Dica do comentário tocável nos Detalhes e título do diálogo que o edita
  ///
  /// In pt, this message translates to:
  /// **'Editar comentário'**
  String get commentEdit;

  /// Texto embaixo do campo do comentário
  ///
  /// In pt, this message translates to:
  /// **'Não aparece para outras pessoas no app.'**
  String get commentHelp;

  /// Contador do campo do comentário
  ///
  /// In pt, this message translates to:
  /// **'{count} de {max}'**
  String commentCounter(int count, int max);

  /// Erro do comentário longo demais
  ///
  /// In pt, this message translates to:
  /// **'Use até {max} caracteres.'**
  String commentTooLong(int max);

  /// Ação do diálogo que apaga o comentário
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get commentDelete;

  /// Ação do diálogo do comentário que fecha sem mudar nada
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commentCancel;

  /// Ação do diálogo que grava o comentário
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get commentSave;

  /// Título da confirmação antes de desmarcar Assistido num filme com nota, comentário ou dia
  ///
  /// In pt, this message translates to:
  /// **'Tirar de “Já vi”?'**
  String get unwatchDialogTitle;

  /// Texto da confirmação antes de desmarcar Assistido
  ///
  /// In pt, this message translates to:
  /// **'Sua nota, seu comentário e o dia em que assistiu também serão apagados.'**
  String get unwatchDialogBody;

  /// Ação segura da confirmação de desmarcar Assistido
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get unwatchDialogCancel;

  /// Ação que desmarca Assistido e apaga a nota, o comentário e o dia
  ///
  /// In pt, this message translates to:
  /// **'Tirar'**
  String get unwatchDialogConfirm;

  /// Título da folha de login que abre ao marcar um filme sem conta
  ///
  /// In pt, this message translates to:
  /// **'Entre para guardar seus filmes e séries'**
  String get signInSheetTitle;

  /// Texto da folha de login que abre ao marcar um filme sem conta
  ///
  /// In pt, this message translates to:
  /// **'Com a conta Google, o que você marcar fica guardado e aparece em qualquer aparelho.'**
  String get signInSheetBody;

  /// Botão Sair desabilitado enquanto o app espera as marcas chegarem ao servidor (até 5 s)
  ///
  /// In pt, this message translates to:
  /// **'Saindo'**
  String get profileSigningOut;

  /// Ação destrutiva no fim do Perfil e botão de confirmar no diálogo (decisão 015)
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get profileDeleteAccount;

  /// Texto de apoio abaixo do Excluir conta
  ///
  /// In pt, this message translates to:
  /// **'Apaga a conta e todos os filmes e séries marcados.'**
  String get profileDeleteAccountHint;

  /// Botão depois de uma exclusão que falhou; exclui sem o diálogo, já confirmado
  ///
  /// In pt, this message translates to:
  /// **'Tentar excluir de novo'**
  String get profileDeleteAccountRetry;

  /// Aviso no Perfil logo depois da exclusão da conta
  ///
  /// In pt, this message translates to:
  /// **'Sua conta foi excluída.'**
  String get profileAccountDeleted;

  /// Título do diálogo de confirmação da exclusão
  ///
  /// In pt, this message translates to:
  /// **'Excluir a conta?'**
  String get deleteAccountDialogTitle;

  /// Texto do diálogo: o que é apagado, que não tem volta e que o seletor do Google abre
  ///
  /// In pt, this message translates to:
  /// **'Vamos apagar os filmes e as séries que você marcou em Já vi, Quero ver e Favoritos, com as notas, os comentários e os dias em que assistiu, as suas listas e a sua conta no app. Não dá para desfazer. Para confirmar, escolha a sua conta Google de novo.'**
  String get deleteAccountDialogBody;

  /// Fecha o diálogo da exclusão sem fazer nada
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get deleteAccountDialogCancel;

  /// Botão Excluir conta desabilitado e skeleton da Estante enquanto a conta é excluída (decisão 015)
  ///
  /// In pt, this message translates to:
  /// **'Excluindo a conta'**
  String get profileDeletingAccount;

  /// Aviso no Perfil quando o logout acharia marcas, notas, dias ou comentários feitos offline e ainda não sincronizados
  ///
  /// In pt, this message translates to:
  /// **'Parte do que você marcou ainda não foi guardada na sua conta. Se sair agora, essa parte se perde.'**
  String get profileUnsyncedWarning;

  /// Confirma o logout apesar das marcas não sincronizadas
  ///
  /// In pt, this message translates to:
  /// **'Sair mesmo assim'**
  String get profileSignOutAnyway;

  /// Desiste do logout para as marcas não sincronizadas chegarem ao servidor
  ///
  /// In pt, this message translates to:
  /// **'Ficar na conta'**
  String get profileStaySignedIn;

  /// Aba da Estante com os filmes assistidos
  ///
  /// In pt, this message translates to:
  /// **'Já vi'**
  String get shelfTabWatched;

  /// Aba da Estante com os filmes que a pessoa quer assistir
  ///
  /// In pt, this message translates to:
  /// **'Quero ver'**
  String get shelfTabWatchlist;

  /// Aba da Estante com os filmes favoritos
  ///
  /// In pt, this message translates to:
  /// **'Favoritos'**
  String get shelfTabFavorite;

  /// Anúncio do leitor de tela enquanto uma aba da Estante carrega
  ///
  /// In pt, this message translates to:
  /// **'Carregando sua Estante'**
  String get shelfLoading;

  /// Vazio da aba Já vi, nos filmes
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme visto ainda. Abra um filme e toque em “Já vi”.'**
  String get shelfMoviesEmptyWatched;

  /// Vazio da aba Quero ver, nos filmes
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme para ver ainda. Abra um filme e toque em “Quero ver”.'**
  String get shelfMoviesEmptyWatchlist;

  /// Vazio da aba Favoritos, nos filmes
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme favorito ainda. Abra um filme e toque em “Favorito”.'**
  String get shelfMoviesEmptyFavorite;

  /// Vazio da aba Já vi, nas séries
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma série vista ainda. Abra uma série e toque em “Já vi”.'**
  String get shelfSeriesEmptyWatched;

  /// Vazio da aba Quero ver, nas séries
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma série para ver ainda. Abra uma série e toque em “Quero ver”.'**
  String get shelfSeriesEmptyWatchlist;

  /// Vazio da aba Favoritos, nas séries
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma série favorita ainda. Abra uma série e toque em “Favorito”.'**
  String get shelfSeriesEmptyFavorite;

  /// Botão do vazio da Estante dos filmes que leva à aba Descobrir
  ///
  /// In pt, this message translates to:
  /// **'Descobrir filmes'**
  String get shelfDiscoverMovies;

  /// Botão do vazio da Estante das séries que leva à aba Descobrir, que abre nos filmes
  ///
  /// In pt, this message translates to:
  /// **'Ir para o Descobrir'**
  String get shelfGoToDiscover;

  /// Rótulo do pôster do filme na Estante quando a cópia do TMDB venceu e está sendo renovada
  ///
  /// In pt, this message translates to:
  /// **'Atualizando dados do filme'**
  String get shelfMovieCopyUpdating;

  /// Rótulo do pôster da série na Estante quando a cópia do TMDB venceu e está sendo renovada
  ///
  /// In pt, this message translates to:
  /// **'Atualizando dados da série'**
  String get shelfSeriesCopyUpdating;

  /// Erro no rodapé da Estante, com os filmes já na tela, ao lado do Tentar de novo
  ///
  /// In pt, this message translates to:
  /// **'Não deu para atualizar a Estante.'**
  String get shelfUpdateFailed;

  /// Convite para entrar na aba Estante sem conta
  ///
  /// In pt, this message translates to:
  /// **'Entre para guardar os filmes e as séries que você viu, quer ver e mais gosta.'**
  String get shelfSignInBody;

  /// Rodapé da aba da Estante quando ela chega ao teto de filmes e ainda há mais
  ///
  /// In pt, this message translates to:
  /// **'Mostrando os {count} filmes mais recentes.'**
  String shelfMoviesCapped(int count);

  /// Rodapé da aba da Estante quando ela chega ao teto de séries e ainda há mais
  ///
  /// In pt, this message translates to:
  /// **'Mostrando as {count} séries mais recentes.'**
  String shelfSeriesCapped(int count);

  /// Aviso na Estante quando a saída da conta falhou; as abas não voltam até sair ou reiniciar
  ///
  /// In pt, this message translates to:
  /// **'Não deu para sair da conta. Tente de novo no Perfil.'**
  String get shelfSignOutFailed;

  /// Botão do aviso de saída que falhou, na Estante, que leva à aba Perfil
  ///
  /// In pt, this message translates to:
  /// **'Ir para o Perfil'**
  String get shelfGoToProfile;

  /// Rótulo da 4ª aba da Estante, com as listas personalizadas (decisão 019)
  ///
  /// In pt, this message translates to:
  /// **'Listas'**
  String get shelfTabLists;

  /// Rótulo do skeleton da aba Listas e da folha Adicionar à lista
  ///
  /// In pt, this message translates to:
  /// **'Carregando suas listas'**
  String get listsLoading;

  /// Vazio da aba Listas
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma lista ainda.'**
  String get listsEmpty;

  /// Botão do vazio da aba Listas, que abre o diálogo do nome
  ///
  /// In pt, this message translates to:
  /// **'Criar lista'**
  String get listsCreateAction;

  /// Botão no topo da aba Listas e item da folha Adicionar à lista; também o título do diálogo de criar
  ///
  /// In pt, this message translates to:
  /// **'Nova lista'**
  String get listsNew;

  /// Aviso abaixo do Nova lista desabilitado, no teto de listas
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao limite de {count} listas.'**
  String listsAtLimit(int count);

  /// Dica do botão de menu de cada lista
  ///
  /// In pt, this message translates to:
  /// **'Opções da lista {name}'**
  String listsOptions(String name);

  /// Item do menu de uma lista
  ///
  /// In pt, this message translates to:
  /// **'Renomear'**
  String get listsRename;

  /// Item do menu de uma lista e ação do diálogo de apagar
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get listsDelete;

  /// Título do diálogo de renomear
  ///
  /// In pt, this message translates to:
  /// **'Renomear lista'**
  String get listsRenameTitle;

  /// Rótulo visível do campo do nome
  ///
  /// In pt, this message translates to:
  /// **'Nome da lista'**
  String get listsNameLabel;

  /// Contador do campo do nome, em unidades que as regras contam (um emoji conta 2)
  ///
  /// In pt, this message translates to:
  /// **'{length}/{max}'**
  String listsNameCounter(int length, int max);

  /// Erro do campo do nome vazio
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome à lista.'**
  String get listsNameEmpty;

  /// Erro do campo do nome longo demais
  ///
  /// In pt, this message translates to:
  /// **'Use até {max} caracteres. Emojis contam 2.'**
  String listsNameTooLong(int max);

  /// Erro do campo do nome com caractere de controle
  ///
  /// In pt, this message translates to:
  /// **'Escreva o nome numa linha só.'**
  String get listsNameControl;

  /// Ação do diálogo de criar lista
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get listsCreate;

  /// Ação do diálogo de renomear lista
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get listsSave;

  /// Ação de cancelar dos diálogos das listas
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get listsCancel;

  /// Título do diálogo de apagar uma lista
  ///
  /// In pt, this message translates to:
  /// **'Apagar a lista {name}?'**
  String listsDeleteTitle(String name);

  /// Texto do diálogo de apagar uma lista
  ///
  /// In pt, this message translates to:
  /// **'Só esta lista é apagada. O que você marcou em Já vi, Quero ver e Favoritos continua guardado, e as outras listas também.'**
  String get listsDeleteBody;

  /// Aviso depois de apagar uma lista
  ///
  /// In pt, this message translates to:
  /// **'Lista apagada.'**
  String get listsDeleted;

  /// Rótulo para o leitor de tela da linha da lista sendo apagada
  ///
  /// In pt, this message translates to:
  /// **'Apagando a lista {name}'**
  String listsDeleting(String name);

  /// Vazio da tela de uma lista
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme nesta lista. Abra um filme e toque em “Adicionar à lista”.'**
  String get listEmpty;

  /// Tela de uma lista apagada em outro aparelho
  ///
  /// In pt, this message translates to:
  /// **'Esta lista foi apagada.'**
  String get listGone;

  /// Botão da tela de uma lista apagada
  ///
  /// In pt, this message translates to:
  /// **'Voltar para as listas'**
  String get listBackToLists;

  /// Dica acima da grade de uma lista: o toque longo não aparece sozinho
  ///
  /// In pt, this message translates to:
  /// **'Para tirar um filme, segure o dedo no pôster.'**
  String get listRemoveHint;

  /// Ação do toque longo num filme da lista e ação do leitor de tela
  ///
  /// In pt, this message translates to:
  /// **'Tirar da lista'**
  String get listRemoveMovie;

  /// Aviso depois de tirar um filme da lista
  ///
  /// In pt, this message translates to:
  /// **'Filme tirado da lista.'**
  String get listMovieRemoved;

  /// Ação do aviso de filme tirado da lista
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get listUndo;

  /// Botão nos Detalhes quando o filme não está em nenhuma lista
  ///
  /// In pt, this message translates to:
  /// **'Adicionar à lista'**
  String get addToListAction;

  /// Botão nos Detalhes quando o filme está em alguma lista
  ///
  /// In pt, this message translates to:
  /// **'Nas suas listas'**
  String get addToListInLists;

  /// Folha Adicionar à lista sem nenhuma lista
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não tem listas.'**
  String get addToListNone;

  /// Tela de uma lista aberta quando a conta sai
  ///
  /// In pt, this message translates to:
  /// **'Você saiu da conta. Suas listas voltam quando você entrar.'**
  String get listSignedOut;

  /// Switch do Perfil que liga o envio de relatórios de erro ao Crashlytics (decisão 022)
  ///
  /// In pt, this message translates to:
  /// **'Enviar relatórios de erro'**
  String get crashReportsTitle;

  /// Texto de apoio do switch de relatórios de erro
  ///
  /// In pt, this message translates to:
  /// **'Se o app falhar, ele envia ao Firebase Crashlytics, do Google, a mensagem do erro e dados do aparelho, como o modelo e a versão do Android, que o Google pode processar fora do Brasil. Não vão nome, e-mail nem os filmes e as séries marcados. Mais detalhes na política de privacidade, em Sobre o app.'**
  String get crashReportsDescription;

  /// Erro ao gravar a escolha do switch de relatórios de erro
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar a sua escolha.'**
  String get crashReportsSaveFailed;

  /// Primeiro chip da lista de gêneros e título da grade sem gênero
  ///
  /// In pt, this message translates to:
  /// **'Todos os gêneros'**
  String get genresAll;

  /// Filtro da grade de um gênero, no chip e no alto da folha
  ///
  /// In pt, this message translates to:
  /// **'País'**
  String get filterCountry;

  /// Opção que tira o filtro de país
  ///
  /// In pt, this message translates to:
  /// **'Qualquer país'**
  String get filterCountryAny;

  /// Filtro da nota do TMDB, no chip e no alto da folha
  ///
  /// In pt, this message translates to:
  /// **'Nota'**
  String get filterRating;

  /// Opção que tira o filtro de nota
  ///
  /// In pt, this message translates to:
  /// **'Qualquer nota'**
  String get filterRatingAny;

  /// Opção do filtro da nota do TMDB
  ///
  /// In pt, this message translates to:
  /// **'Nota {value} ou mais'**
  String filterRatingAtLeast(int value);

  /// Escolha do gênero no sorteio, no chip e no alto da folha
  ///
  /// In pt, this message translates to:
  /// **'Gênero'**
  String get filterGenre;

  /// Opção que tira a escolha do gênero
  ///
  /// In pt, this message translates to:
  /// **'Qualquer gênero'**
  String get filterGenreAny;

  /// Filtro da duração do filme, no chip e no alto da folha
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get filterRuntime;

  /// Opção que tira o filtro de duração
  ///
  /// In pt, this message translates to:
  /// **'Qualquer duração'**
  String get filterRuntimeAny;

  /// Filmes de até 90 minutos
  ///
  /// In pt, this message translates to:
  /// **'Até 1h30'**
  String get filterRuntimeUpTo90;

  /// Filmes de até 120 minutos
  ///
  /// In pt, this message translates to:
  /// **'Até 2 horas'**
  String get filterRuntimeUpTo120;

  /// Filmes de mais de 120 minutos
  ///
  /// In pt, this message translates to:
  /// **'Mais de 2 horas'**
  String get filterRuntimeOver120;

  /// Botão do Descobrir e título da tela que sorteia um filme ou uma série
  ///
  /// In pt, this message translates to:
  /// **'O que ver hoje?'**
  String get tonightTitle;

  /// Abre os detalhes do título sorteado
  ///
  /// In pt, this message translates to:
  /// **'Ver detalhes'**
  String get tonightOpen;

  /// Sorteia outro título com as mesmas escolhas
  ///
  /// In pt, this message translates to:
  /// **'Sortear outro'**
  String get tonightAgain;

  /// Leitor de tela, durante o sorteio
  ///
  /// In pt, this message translates to:
  /// **'Sorteando'**
  String get tonightLoading;

  /// Sorteio sem título, ou só com títulos que a pessoa já viu
  ///
  /// In pt, this message translates to:
  /// **'Nada novo com essas escolhas.'**
  String get tonightEmpty;

  /// Chip que tira os desenhos animados da grade de um gênero e do sorteio
  ///
  /// In pt, this message translates to:
  /// **'Sem desenhos'**
  String get filterNoAnimation;

  /// Chip que mostra os filtros menos usados na grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Mais filtros'**
  String get filterMore;

  /// Filtro da década de estreia, no chip e no alto da folha
  ///
  /// In pt, this message translates to:
  /// **'Década'**
  String get filterDecade;

  /// Opção que tira o filtro de década
  ///
  /// In pt, this message translates to:
  /// **'Qualquer década'**
  String get filterDecadeAny;

  /// Uma década, pelo primeiro ano dela (Anos 1990)
  ///
  /// In pt, this message translates to:
  /// **'Anos {year}'**
  String filterDecadeOf(int year);

  /// As décadas mais antigas, num só item
  ///
  /// In pt, this message translates to:
  /// **'Antes de {year}'**
  String filterDecadeBefore(int year);

  /// Filtro da classificação indicativa, no chip e no alto da folha
  ///
  /// In pt, this message translates to:
  /// **'Classificação'**
  String get filterAge;

  /// Opção que tira o filtro de classificação
  ///
  /// In pt, this message translates to:
  /// **'Qualquer classificação'**
  String get filterAgeAny;

  /// A classificação mais alta aceita; zero é só a Livre
  ///
  /// In pt, this message translates to:
  /// **'{years, plural, =0{Livre} other{Até {years} anos}}'**
  String filterAgeUpTo(int years);

  /// Filtro do assunto do título, no chip e no alto da folha
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get filterTheme;

  /// Opção que tira o filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Qualquer tema'**
  String get filterThemeAny;

  /// Filtro do estúdio do filme, no chip e no alto da folha
  ///
  /// In pt, this message translates to:
  /// **'Estúdio'**
  String get filterStudio;

  /// Opção que tira o filtro de estúdio
  ///
  /// In pt, this message translates to:
  /// **'Qualquer estúdio'**
  String get filterStudioAny;

  /// Filtro da emissora ou do serviço que lançou a série
  ///
  /// In pt, this message translates to:
  /// **'Emissora'**
  String get filterNetwork;

  /// Opção que tira o filtro de emissora
  ///
  /// In pt, this message translates to:
  /// **'Qualquer emissora'**
  String get filterNetworkAny;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Anime'**
  String get themeAnime;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Fatos reais'**
  String get themeTrueStory;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Baseado em livro'**
  String get themeBook;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Biografia'**
  String get themeBiography;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Casamento'**
  String get themeWedding;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Dinossauros'**
  String get themeDinosaurs;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Escola'**
  String get themeHighSchool;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Espaço'**
  String get themeSpace;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Esporte'**
  String get themeSports;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Futuro sombrio'**
  String get themeDystopia;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Magia'**
  String get themeMagic;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Musical'**
  String get themeMusical;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Natal'**
  String get themeChristmas;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Piratas'**
  String get themePirates;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Robôs'**
  String get themeRobots;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Roubos e golpes'**
  String get themeHeist;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Serial killer'**
  String get themeSerialKiller;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Super-heróis'**
  String get themeSuperheroes;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Vampiros'**
  String get themeVampires;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Viagem no tempo'**
  String get themeTimeTravel;

  /// Opção do filtro de tema
  ///
  /// In pt, this message translates to:
  /// **'Zumbis'**
  String get themeZombies;

  /// Botão do vazio de uma grade filtrada
  ///
  /// In pt, this message translates to:
  /// **'Limpar filtros'**
  String get filterClear;

  /// Título da escolha dos serviços, entrada do Perfil e filtro da grade
  ///
  /// In pt, this message translates to:
  /// **'Meus streamings'**
  String get streamingsTitle;

  /// Dica do x do filtro ligado, que o desliga
  ///
  /// In pt, this message translates to:
  /// **'Desligar “Meus streamings”'**
  String get streamingsTurnOff;

  /// Explicação no alto da escolha dos serviços
  ///
  /// In pt, this message translates to:
  /// **'Marque os serviços que você assina. Na Buscar e no sorteio, o filtro “Meus streamings” mostra só o que eles têm por assinatura ou de graça.'**
  String get streamingsIntro;

  /// Anúncio do leitor de tela durante o carregamento
  ///
  /// In pt, this message translates to:
  /// **'Carregando os serviços'**
  String get streamingsLoading;

  /// Vazio da escolha dos serviços
  ///
  /// In pt, this message translates to:
  /// **'Nenhum serviço por aqui agora.'**
  String get streamingsEmpty;

  /// Aviso quando o aparelho não guardou a marca
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar a sua escolha.'**
  String get streamingsSaveFailed;

  /// Botão que fecha a escolha dos serviços
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get streamingsDone;

  /// Vazio da grade filtrada
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme com esses filtros.'**
  String get exploreMoviesEmpty;

  /// Vazio da grade filtrada
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma série com esses filtros.'**
  String get exploreSeriesEmpty;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Brasil'**
  String get countryBrazil;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Alemanha'**
  String get countryGermany;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Argentina'**
  String get countryArgentina;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Coreia do Sul'**
  String get countrySouthKorea;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Espanha'**
  String get countrySpain;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Estados Unidos'**
  String get countryUnitedStates;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'França'**
  String get countryFrance;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Índia'**
  String get countryIndia;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Itália'**
  String get countryItaly;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Japão'**
  String get countryJapan;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'México'**
  String get countryMexico;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Portugal'**
  String get countryPortugal;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Reino Unido'**
  String get countryUnitedKingdom;

  /// País no filtro da grade de um gênero
  ///
  /// In pt, this message translates to:
  /// **'Turquia'**
  String get countryTurkey;

  /// Opção que tira o filtro da nota pessoal na Estante
  ///
  /// In pt, this message translates to:
  /// **'Com ou sem nota'**
  String get myRatingFilterOff;

  /// Opção do filtro da nota pessoal
  ///
  /// In pt, this message translates to:
  /// **'5 estrelas'**
  String get myRatingFive;

  /// Opção do filtro da nota pessoal
  ///
  /// In pt, this message translates to:
  /// **'Só os que têm nota'**
  String get myRatingAny;

  /// Vazio do filtro da nota pessoal
  ///
  /// In pt, this message translates to:
  /// **'Nenhum filme com essa nota.'**
  String get shelfMoviesEmptyRated;

  /// Vazio do filtro da nota pessoal
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma série com essa nota.'**
  String get shelfSeriesEmptyRated;

  /// Opção do filtro da nota pessoal
  ///
  /// In pt, this message translates to:
  /// **'{stars} estrelas ou mais'**
  String myRatingAtLeast(int stars);

  /// Rodapé do filtro da nota pessoal no teto da Estante
  ///
  /// In pt, this message translates to:
  /// **'Mostrando {count}, da maior nota para a menor.'**
  String shelfRatedCapped(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
