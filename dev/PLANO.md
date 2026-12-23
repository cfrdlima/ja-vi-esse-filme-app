# Plano — Já vi este filme ? (Flutter)

> Fonte da verdade do que construir. Atualizado por `/fechar-sessao`.

## Última sessão
**071 — Sem desenhos animados no sorteio e na busca** (fechada em 2026-12-23) · [log](sessoes/071-sem-desenhos-animados.md)
Chip "Sem desenhos" (`without_genres=16`) no sorteio e nas grades de gênero da Buscar, sem conflito com o gênero Animação, o tema Anime e os estúdios de desenho, e mantido na troca Filmes | Séries do sorteio. APK 0.4.3 gerado.
**Próximo passo:** o usuário confere a 0.4.3 no celular da mãe. Se ela pedir o filtro sempre ligado, a preferência no Perfil (backlog). Depois da aprovação do app, a Fase 9.

## Fase 0 — Fundação
- [x] Criar projeto (`io.github.cfrdlima.ja_vi_esse_filme`), `analysis_options.yaml`, `.gitignore` com `env/*.json` (exceto `example.json`)
- [x] `analysis_options.yaml` estrito (`strict-casts`, `strict-inference`, `strict-raw-types`, `avoid_dynamic_calls`, `unawaited_futures`, `avoid_print`…)
- [x] Manifest: permissão `INTERNET` no `main`, `android:allowBackup="false"` e `usesCleartextTraffic="false"` explícito (antes do `core/network`)
- [x] README do projeto e descrição real no `pubspec.yaml`
- [x] `.gitignore`: remover o bloco duplicado e acrescentar `.env*`
- [x] `setup-claude.sh` atualizado (citar a skill `ui-ux-pro-max`)
- [x] Registrar a justificativa do minSdk 24 (decisão curta ou `CLAUDE.md`)
- [x] Handlers globais de erro no `main.dart` (`FlutterError.onError` e `PlatformDispatcher.instance.onError`)
- [x] `core/config` lendo `--dart-define-from-file` + `env/example.json` (token v4 de leitura; atualizar o README junto)
- [x] Gerar design system com `ui-ux-pro-max` (stack Flutter) → `design-system/ja-vi-esse-filme/MASTER.md`
- [x] `core/theme` com tokens do `MASTER.md` (tema escuro, fontes empacotadas)
- [x] `core/network`: cliente TMDB com falhas tipadas (rede, 401, 404, 429, 5xx) — TDD com `MockClient`
- [x] `core/network`: autenticar com o token v4 em `Authorization: Bearer`, sem `api_key` na query (auditoria da sessão 002)
- [x] Redator de segredos (`api_key`, `session_id`, `request_token`) aplicado no `report` dos handlers, que em release ainda precisa de um destino real (o `developer.log` não aparece)
- [x] `go_router` com shell de navegação (Descobrir / Buscar / Estante / Perfil)
- [x] CI (GitHub Actions): format, analyze, test, gitleaks, com a versão do Flutter fixada (3.44.5)
- [x] Confirmar decisão 001 (chave TMDB e proxy)

## Antes da Fase 1
- [x] Decisão: strings de UI centralizadas (`flutter_localizations` + ARB) ou em constantes
- [x] Decisão: `intl` para datas e números em pt-BR (dependência nova)
- [x] Política de privacidade (o que o app coleta, LGPD), para a tela "Sobre"

## Fase 1 — Explorar (sem login)
- [x] Descobrir: populares com paginação infinita (sessão 008)
- [x] Descobrir: em cartaz (`region=BR`) e melhor avaliados, com seletor na tela, generalizando o notifier (`PagedMoviesNotifier`) e usando o `retryAfter` do 429 no botão "Tentar de novo" (sessão 009)
- [x] Declarar em `docs/PRIVACIDADE.md` o cache de imagens (`cached_network_image`): prazo e como apagar
- [x] Busca com debounce e estados vazio/erro, com `include_adult=false` (público 13+, política de privacidade) (sessão 010)
- [x] Detalhes do filme: sinopse, gêneros, duração, nota, elenco (sessão 011)
- [x] Hero do pôster entre a grade e os detalhes, com tag única por navigator de aba (sessão 012)
- [x] Trailers (abrir YouTube externo com host validado) (sessão 013)
- [x] Tela "Sobre" com atribuição ao TMDB, política de privacidade e licenças das fontes (`LicenseRegistry`). Antes dela, criar o repositório público de suporte e publicar a política seguindo o procedimento da decisão 006. O link vai só para o Pages e exige aprovar o `url_launcher` (sessão 014)

## Fase 2 — Conta própria (Firebase, decisão 010)
- [x] Replanejar a conta: conta própria com login do Google no Firebase no lugar da sessão do TMDB (decisão 010) (sessão 015)
- [x] Setup do Firebase. Antes do `flutterfire configure`, o `google-services.json` e o `firebase_options.dart` já estão no `.gitignore`. O usuário cria o projeto (Firestore em `southamerica-east1`, **em modo de produção**, nunca em "modo de teste"), o app Android, o SHA-1 de debug e liga o provedor Google. Depois vêm o `flutterfire configure` e a decisão sobre versionar o `firebase_options.dart` e o `google-services.json`. Se forem versionados, a chave é restrita antes do commit (pacote, SHA-1 e só as APIs usadas) e a exceção no `.gitleaksignore` vai por fingerprint. A outra opção é gerá-los no CI. O `Firebase.initializeApp` entra no `main.dart` sem quebrar os handlers de erro
- [x] Regras do Firestore (`firestore.rules`): só o dono lê e escreve `users/{uid}/…`, e o dono pode apagar todos os documentos dele. Validação de campos e tamanhos, e testes no Emulator Suite e no CI, que cobrem:
  - nenhum `match /{document=**}` com `allow`;
  - leitura de outro `uid` negada;
  - acesso sem login negado;
  - `collectionGroup` negado.

  Vem antes do login e de qualquer escrita. (sessão 017)
- [x] Domínio da conta: entidade do usuário (`uid`, nome, e-mail, foto), contrato do repositório (usuário atual em stream, entrar, sair e excluir) e falhas tipadas (login cancelado, sem rede, conta desativada). O cancelamento não é erro (sessão 018)
- [x] Login com o Google: `google_sign_in` nativo (só a identidade básica, sem escopos extras) e credencial no `FirebaseAuth`, injetado no `main.dart`, com fakes nos testes. Na mesma entrega:
  - o `data_extraction_rules.xml` (+ `fullBackupContent`), excluindo pelo menos `sharedpref` (token do Auth) e `database` (cache do Firestore) do `cloud-backup` e do `device-transfer`;
  - o redator de segredos com JWT (`eyJ…`), `ya29.…`, `idToken`, `accessToken`, `refreshToken` e e-mail.
  - o fake do `AuthRepository` em `test/helpers/`, com o formato que os testes do estado pedirem;
  - o `failureGeneric` neutro, porque hoje ele cita o TMDB;
  - o `AppUser` recusando `uid` com `/` ou espaço nas pontas, e a `data` montando o caminho com `collection('users').doc(uid)`;
  - a tradução dos erros do SDK sem `e.message`, `e.email` nem `e.credential` (pendências da sessão 018).

  (sessão 019)
- [x] Perfil logado e deslogado: botão "Entrar com Google" (diretrizes de marca do Google), nome e foto, e os 4 estados (consultar a `ui-ux-pro-max`) (sessão 020)
- [x] Modelo dos dados do filme (decisão 013): um documento por filme com a cópia do título e do `poster_path` (nunca a imagem) e `cachedAt` para o limite de 6 meses dos termos do TMDB, as marcas como timestamps do servidor, as regras e os testes no emulador, o domínio e a camada `data` sobre o `cloud_firestore` (sessão 021, que reordenou este bloco: o login opcional e o logout dependiam de algo que ainda não existia)
- [x] Marcar como **assistido**, **quero assistir** e **favorito** nos detalhes, com atualização otimista e erro com "tentar de novo". Na mesma entrega, o **login opcional** e o **logout completo** (item abaixo), porque o "Marcar" liga o cache do Firestore no aparelho, e só o logout completo o limpa (`security-auditor` da 021). O login opcional: marcar sem conta (`SignInRequiredFailure`) leva ao login e volta para onde estava. Também entram a montagem do `ShelfRepository` no `main.dart` (o `currentUid` vindo do Firebase Auth) e o fake dele em `test/helpers/`. Atenção: offline, o future do `set` só completa quando o servidor confirma, então a UI não espera por ele para mostrar a marca
- [x] Logout na ordem da decisão 010: cancelar os streams; `terminate()`; `clearPersistence()`; `signOut()` do Firebase e do Google; recriar a instância. Teste: a falha ao limpar o cache não deixa a sessão aberta. Entra na mesma sessão do "Marcar", que é quando o Firestore passa a ter cache no aparelho, e cancela também os streams do `ShelfRepository`
- [x] Estante: abas Assistidos, Quero assistir e Favoritos, com paginação e os 4 estados
- [x] Excluir a conta pelo app, na ordem das decisões 010 e 015: reautenticar com o Google antes de apagar; documentos das subcoleções da lista fixa (`UserCollections`, conferida com as regras) em lotes confirmados pelo servidor, com prazo de 15 s por passo; `user.delete()`; `disconnect()`; limpeza local. Teste no emulador de que não sobra nada em `users/{uid}` (sessão 024)
- [x] Excluir a conta pela web, com pedido por e-mail (decisão 015): página no Pages com o que é apagado e como pedir, o endereço de suporte e o prazo de atendimento (sessão 025: `cfrdlima.github.io/ja-vi-esse-filme-suporte/excluir-conta/`, atendimento pelo procedimento local `dev/ATENDIMENTO-EXCLUSAO.md`, fora do git, decisão 016). Antes da loja: a URL no formulário de Segurança dos dados e o nome do desenvolvedor no Play Console igual ao da página
- [x] Script local de limpeza mensal do Firestore com o Admin SDK (decisão 017) (sessão 027: `firestore/cleanup/`, `dev/LIMPEZA-MENSAL.md`; primeira execução em 2026-12-03, sessão 033): cópias do TMDB com mais de 180 dias (renovar pelo TMDB ou adaptar regras e app, decidido na sessão) e `users/{uid}` sem conta no Auth; testes no emulador, saída só com contagens e a primeira execução. **Antes da publicação da 2.0**
- [x] Política de privacidade 2.0 (**publicada em 2026-12-03, sessão 033**): **Texto pronto na sessão 026** (`docs/PRIVACIDADE.md`); a publicação esperou o script da 017 (primeira execução feita em 2026-12-03, sessão 033), o S7 e o aceite dos termos de tratamento de dados do Firebase no console, e a prova de rede sem conta. conta Google, Firestore e região, Google como operador, transferência internacional do Auth, base legal, prazo e exclusão. **Portão de release (sessão 020): o botão de login já está no Perfil, então nenhum APK sai do ambiente de desenvolvimento antes da 2.0 publicada.** Conteúdo pedido pelo `security-auditor` da 020: dados da conta (nome, e-mail, foto e `uid`) e a finalidade; a foto só no cache em memória, baixada direto do `googleusercontent.com`, com o Google recebendo IP e user-agent; a conta no Firebase nasce no primeiro login, ao escolher a conta no seletor; o SDK do FirebaseAuth registra o `uid` no logcat local, sem envio pelo app; nada vai para backup nem para outro aparelho. Da sessão 021 (decisão 013 e `security-auditor`): o Firestore guarda, por filme marcado, o título e o caminho do pôster copiados do TMDB (nunca a imagem) e as datas em que cada marca entrou, na região `southamerica-east1`. Sobre o prazo, dizer só o que o app garante: a cópia é renovada quando o filme é marcado ou aparece na Estante (sessão 023: só as cópias das páginas carregadas, até 200 por aba), uma cópia vencida não aparece como atual, e a limpeza com o Admin SDK (mecanismo decidido antes da publicação) apaga as cópias paradas e também os `users/{uid}` sem conta no Firebase Auth (documentos órfãos de outro aparelho depois da exclusão, sessão 024). Uma cópia das marcas, dos títulos e dos caminhos fica no cache local do Firestore no aparelho até o logout, e as escritas feitas offline ficam guardadas no aparelho até sincronizar. Da sessão 022 (`security-auditor`): sair da conta remove do app o cache do Firestore, sem prometer apagamento seguro ou irrecuperável (o `clearPersistence` não sobrescreve os arquivos); as marcas feitas offline que ainda não chegaram ao servidor são apagadas no logout, e o app avisa antes de sair; se a limpeza falhar, o cache fica no aparelho até a próxima abertura do app sem conta (que tenta de novo) ou até "Limpar armazenamento" nas configurações do Android. Não dizer que o token é "cifrado", porque ele fica em SharedPreferences, protegido só pelo sandbox. Da sessão 023 (`security-auditor`): ao abrir a Estante, o app consulta sozinho o TMDB (`GET /movie/{id}`) sobre os filmes com a cópia vencida, para renová-la, e o TMDB recebe o IP e os ids desses filmes; a política dizia que o TMDB recebe "os filmes que você abre", com base legal "a seu pedido" (inciso V), que precisa ser revista para essa consulta. Da sessão 024 (decisão 015): a exclusão pelo app apaga as marcas, as cópias do TMDB e a conta no Firebase Auth, revoga o acesso do app à conta Google e limpa o cache do aparelho; a exclusão pela web é um pedido por e-mail, atendido pelo dono do projeto, com o endereço e o prazo; o e-mail recebido no pedido também é dado pessoal, com finalidade e prazo de guarda. Da sessão 025 (decisão 015 emendada): o pedido por e-mail vai para `xbtechnologies.app@gmail.com` e é atendido em até 15 dias; a mensagem e a resposta ficam 6 meses depois do atendimento, como registro; o Google remove os dados dos sistemas ativos e dos backups em até cerca de 180 dias e guarda os IPs do login por algumas semanas; a política 2.0 aponta para a página `excluir-conta/` e repete o que ela promete, sem divergir. Do `/revisar` da 025: base legal da guarda das mensagens do pedido (exercício regular de direitos, art. 7º, VI); os 15 dias como compromisso do projeto, sem citar o art. 19, II; o site do suporte no GitHub Pages carrega o `anchor-js` do cdnjs, e o GitHub e a Cloudflare recebem o IP de quem abre as páginas; conferir no console que o Firestore não tem backup agendado, PITR nem export (se tiver, entra no prazo de retenção). Do `security-auditor` da 024: a revogação do acesso na conta Google é tentada, não garantida (indicar `myaccount.google.com/permissions`), e a limpeza do aparelho segue o que já vale para o logout; o estado parcial (documentos apagados e conta viva e vazia até a próxima tentativa); o Google mantém backups e logs por um prazo próprio depois da exclusão (conferir o prazo na documentação do Firebase e do Google Cloud antes de escrever, sem prometer apagamento imediato e irrecuperável); outros aparelhos com a conta aberta guardam a cópia local até saírem da conta ou abrirem o app sem conta, e podem recriar documentos por até cerca de 1 h, que a varredura do Admin SDK apaga; no pedido por e-mail, como a identidade é conferida (o pedido sai do endereço da própria conta Google) e o que o dono do projeto vê no console ao atender (`uid`, e-mail e marcas). Publicada no Pages (decisão 006) antes de uma versão com login chegar ao usuário

## Fase 3 — "Já vi esse filme"
- [x] Nota pessoal e data em que assistiu, no documento do filme (sessão 028, decisão 018: `rating` de 1 a 10 em meias estrelas e `watchedOn` escolhido pelo usuário, só com o Assistido)
- [x] Listas personalizadas (criar, renomear, apagar, adicionar e remover filme), com o nome validado e o tamanho máximo no domínio, e as regras do Firestore cobrindo as listas. **Decisão 019 (sessão 029):** o vínculo é o mapa `lists` no documento do filme, e as listas ficam em `users/{uid}/lists/{listId}` só com o nome; não há `items` nem exclusão aninhada, e a exclusão da conta só ganha a coleção `lists`

## Fase 4 — Polimento e release
- [x] Acessibilidade e fonte grande. **Sessão 030:** decisão 020 (fonte 2x em 320dp e as três guidelines em toda tela, com o ajudante `test/helpers/accessibility.dart`), o `showActionSnackBar` no lugar do `SnackBarAction`, que vazava com a fonte 2x, a troca de tela e de aba sem animação com o reduzir movimento, e os itens S6 e S7 da revisão da 011. Exceção registrada: o calendário do Material abaixo de cerca de 392dp. Falta conferir no aparelho, com login, a Estante, as Listas e os avisos com a fonte 2x
- [x] Ícone, splash, nome do app. **Sessão 031, decisão 021:** nome "Já vi este filme ?", sofá original no ícone adaptativo e nos PNGs legados, splash claro do Android 7 ao 16 e o título na tela de recentes. Falta conferir na API 24 e 25 e republicar a página de exclusão com o nome novo antes do nome novo na loja
- [x] Crash reporting. **Sessão 032, decisão 022:** Crashlytics opt-in, desligado no manifest e ligado pelo switch "Enviar relatórios de erro" do Perfil (o consentimento fica no próprio SDK); só o texto mascarado pelo `redactSecrets` sai, sem `setUserIdentifier`; o log local só em debug; a política 3.3, 4, 6, 7 e 8 descreve o serviço. APIs do Crashlytics e do Installations na restrição da chave. Conferido no emulador e no console
- [x] Política de privacidade (sessão 033; automatizados em `test/docs/privacy_policy_test.dart`: o marcador, a vigência e a versão do cache citada; conferidos à mão e registrados no log: a cópia publicada, as permissões do manifest mesclado e os números do cache no código do pacote): nenhum marcador `A REVISAR`, vigência com data explícita, cópia publicada igual ao `docs/PRIVACIDADE.md` e permissões do manifest mesclado iguais às da política, e os números do cache de imagens (30 dias, cerca de 200) conferidos no `flutter_cache_manager` da versão em uso
- [x] App Check do Firebase com enforcement no Firestore e no Auth, e o provedor de debug no desenvolvimento (decisões 010 e 023, **sessão 034**): Play Integrity em release ("Play e APK direto"), token de debug só fora do release (some do binário na compilação), enforcement aplicado no Firestore e no Auth com teste negativo (403), `localhost` fora do Auth, alerta de uso do Firestore no Cloud Monitoring e política 2.1 publicada em 2026-12-11. A prova de rede sem conta mostrou que o App Check **não** fala com o Google sem conta: ele só atesta quando o app usa o Auth ou o Firestore (seção 3.5 da política)
- [x] Build release ofuscado e assinado. **Sessão 035, decisão 024:** chave de upload fora do git, build release que falha sem o `key.properties`, `--obfuscate --split-debug-info` nos comandos, plugin Gradle do Crashlytics (mapping do R8) e envio dos símbolos do Dart, com a simbolização conferida no console
- [x] Plano refeito para o uso da família, sem loja (decisão 025, sessão 036): saíram daqui o proxy, os itens do Play Console e a prova de rede com conta, que foi para o BACKLOG

## Fase 5 — Séries (decisão 026)
Filmes e séries separados por um seletor "Filmes | Séries" no topo das telas. Interface o mais simples possível, para quem tem pouca prática com o celular. Cada item é uma sessão, com TDD.
- [x] Séries no Descobrir (sessão 037): o seletor, e Em alta, No ar e Mais bem avaliadas, com a paginação infinita dos filmes. Nos filmes, "Em alta" no lugar de "Populares" e "Em breve" (decisão 027)
- [x] App só na vertical: não deixar a tela virar na horizontal (pedido do usuário, sessão 038)
- [x] Detalhes da série (sessão 038): sinopse, gêneros, número de temporadas, nota, elenco (`aggregate_credits`) e trailers
- [x] Séries na Buscar (sessão 039), com o mesmo seletor (`/search/tv`, `include_adult=false`). Um campo só: trocar o seletor busca o mesmo termo do outro lado
- [x] Estante das séries, dados (sessão 040): coleção `users/{uid}/series`, com as regras e os testes no emulador, o domínio, a camada `data`, a exclusão da conta e a limpeza mensal
- [x] Estante das séries, telas (sessão 041): marcar, nota e dia nos Detalhes, e o seletor na Estante, com as abas revistas para ficarem simples. Na mesma entrega (`/revisar` da 040):
  - montar o `ShelfRepository` e o `TmdbSeriesCopySource` das séries, e fechar os streams delas no logout (`closeUserDataStreams`), com teste;
  - conferir no emulador um filme e uma série com o mesmo id;
  - o `profileDeleteAccountHint` ("Apaga a conta e todos os filmes marcados.") citando as séries;
  - a política de privacidade nova, publicada antes de o APK sair: seções 3.1 e 4 (o TMDB recebe os ids das séries com a cópia vencida ao abrir a Estante), 3.2 (o registro por série, as listas só com filmes, a limpeza mensal com as séries e a série que some do TMDB), 3.3, 3.4, 3.5, 6, 7, 8 e 9 (onde diz "filmes marcados") e 12 (versão e vigência);
  - a página de exclusão (`docs/EXCLUSAO-DA-CONTA.md`) com as marcas, a nota, o dia e a cópia das séries;
  - todos os aparelhos da família atualizados juntos: um APK antigo não apaga `series` ao excluir a conta, e o resto só sai na limpeza mensal

## Fase 6 — Mais para descobrir (decisão 027)
Vale para filmes e séries, com os endpoints da decisão 027. Referência só de produto: o projeto web (`cfrdlima/Ja-vi-esse-filme`), sem portar código. Cada item é uma sessão.
- [x] Onde assistir no Brasil (sessão 042), no alto dos Detalhes, com a atribuição ao JustWatch e o host dos logos validado
- [x] Classificação indicativa do Brasil nos Detalhes (sessão 043), por extenso no cabeçalho
- [x] Recomendados nos Detalhes (sessão 044), com os Semelhantes de reserva e os Detalhes empilhados
- [x] Página do ator (sessão 045): foto, biografia e os filmes e séries em que atuou, aberta pelo elenco
- [x] A saga completa (sessão 046): os filmes da coleção, nos Detalhes do filme, na ordem de lançamento
- [x] Temporadas e episódios da série (sessão 047), só leitura
- [x] Explorar por gênero (sessão 048), na Buscar (`include_adult=false`)

## Fase 7 — Entrega para a família (decisão 025)
- [x] Revisão de simplicidade (sessão 050): percorrer o app inteiro com a fonte grande, pensando em quem tem pouca prática com o celular (textos, número de opções por tela, abas escondidas pela rolagem). As telas com conta foram revistas só por código e teste: olhar no aparelho da família
- [x] Cópia do keystore e da senha fora da máquina (feita pelo usuário, confirmada em 2026-12-16)
- [x] Registro do pacote no Play Console (emenda da decisão 025): registrado em 2026-12-16 com o certificado de release, o mesmo dos APKs 0.2.0 e 0.3.0
- [x] (política 2.2, publicada em 2026-12-16, sessão 041) Política de privacidade com as séries buscadas na Buscar, as listas abertas no Descobrir e as séries abertas nos Detalhes, também pela Buscar (seções 2, 3.1 e 4), publicada **antes de qualquer APK com séries** chegar à família (`security-auditor` da 037); se a Fase 5 já tiver publicado o texto, só conferir
- [x] Texto da política 2.3 (sessão 049): gêneros, pessoas, coleções, temporadas, logos dos serviços de streaming e as imagens baixadas ao abrir os Detalhes (`docs/PRIVACIDADE.md`)
- [x] Política 2.3 publicada no repositório de suporte (sessão 051, 2026-12-16)
- [ ] APK release 0.2.0 (gerado na sessão 052) instalado e conferido num aparelho da família: login, Descobrir, Buscar, Estante, listas e atualização por cima da versão anterior. Atualizar juntos todos os aparelhos da família: um APK anterior às séries não as apaga ao excluir a conta (sessão 041) Instalado pelo usuário em 2026-12-16, em teste

## Fase 8 — Pedidos do usuário depois da 0.2.0
Filmes e séries seguem separados (decisão 026). Cada item é uma sessão.
- [x] Títulos em Inter negrito no lugar da Playfair Display (sessão 053)
- [x] Filtros por país e por nota do TMDB na Buscar (sessão 054), junto do gênero e com "Todos os gêneros"
- [x] Filtro pela nota do próprio usuário na Estante, na aba Já vi (sessão 055)
- [x] "Meus streamings" (sessão 056): escolher uma vez os serviços e ver só o que eles têm no Brasil ([028](decisoes/028-meus-streamings-no-aparelho.md))
- [x] Próximo episódio e situação nos Detalhes da série, e busca por ator ou diretor (sessão 057)
- [x] "O que ver hoje?": sorteio de um título bem avaliado, com gênero e duração à escolha (sessão 058)
- [x] Mais filtros: década (filmes e séries), duração e classificação indicativa (só filmes) (sessão 059)
- [x] Por tema e por estúdio (filmes) ou emissora (séries) (sessão 060)
- [x] Atores em alta na semana (`/trending/person/week`), no inicial da Buscar (sessão 061)
- [x] Fotos do filme e da série (`images`), na faixa dos Detalhes e em tela cheia. Emenda a decisão 027, que deixava a galeria de fora (sessão 062)
- [x] Política de privacidade revista com os dados novos, publicada antes do APK (2.4, sessão 063)
- [x] APK release com os itens da fase: 0.3.0 (sessão 063)
- [x] Trocar os serviços de streaming sem ir ao Perfil (sessão 065)
- [x] No sorteio, todos os filtros da Buscar: país, nota, década, tema, classificação indicativa e estúdio ou emissora (sessão 066)
- [x] Comentário curto da própria pessoa embaixo da nota (sessão 067): decisão própria, porque a 018 o deixou de fora, tamanho máximo no domínio e nas regras, e revisão da política de privacidade
- [x] Regras do Firestore com o `comment` (sessão 067) publicadas no Firebase, antes do APK (sessão 068)
- [x] Política de privacidade 2.5 publicada antes do APK, com o sorteio (sessão 066) e o comentário (sessão 067) (sessão 068)
- [x] APK release com as sessões 064 a 067: 0.4.0 (sessão 068)
- [x] Depois do teste da 0.4.0: "Meus streamings" sempre abre a escolha, Filmes | Séries no sorteio, comentário em destaque e APK 0.4.1 (sessão 069)
- [x] O sorteado cabe inteiro na tela com os filtros abertos, e APK 0.4.2 (sessão 070)
- [ ] APK 0.4.0 instalado em todos os aparelhos juntos: um APK antigo que desmarca o Já vi de um título com comentário o apaga da Estante (decisão 029). Conferir o comentário com a conta de verdade
- [ ] APK 0.4.0 conferido num aparelho da família: login, Estante, "O que ver hoje?" pulando o que já foi visto, e atualização por cima da versão anterior

## Fase 9 — Notificações push (Firebase Cloud Messaging)
Só começa quando o usuário disser que o app está aprovado e sem mais alterações (pedido de 2026-12-16).
- [ ] Decisão própria: o que avisa, quem envia (o plano Spark não roda Cloud Functions), permissão do Android 13, token no Firestore e nas regras, exclusão da conta e política de privacidade
