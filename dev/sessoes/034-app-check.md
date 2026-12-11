# Sessão 034 — Fase 4: App Check do Firebase

**Data**: 2026-12-03 · **Branch**: `feature/034-app-check` · **Status**: fechada (2026-12-11)

## Objetivo
Ligar o App Check do Firebase (item da Fase 4, portão de release de qualquer APK com login): Play Integrity em release, provedor de debug no desenvolvimento com o token fora do git, e enforcement no Firestore e no Auth depois de as métricas mostrarem só tráfego verificado. Junto: política 2.1 publicada, `localhost` fora dos domínios autorizados do Auth e alerta de uso no Firebase.

## Checklist

### Decisão e dependência (antes do código)
- [x] Confirmar a dependência `firebase_app_check` (0.5.2, `firebase_core ^5.1.0`, Flutter >= 3.44) com o usuário. **Ok** do usuário; `flutter pub add` feito
- [x] `/decisao` 023: provedores (Play Integrity em release, debug em desenvolvimento), onde vive o token de debug (`env/dev.json` via `AppConfig`, nunca no git nem em log), o que acontece com APK fora da Play Store, ordem do enforcement e falha do `activate` sem derrubar o app

### Config do token de debug (TDD, `core/config`)
- [x] RED: `AppConfig` lê `APP_CHECK_DEBUG_TOKEN` opcional (vazio em release); teste do parse e de que o token nunca aparece no `toString`/mensagens. **Mudou:** o `AppConfig` só expõe o `String.fromEnvironment` (como o `appVersion`); a validação ficou no `chooseAttestation` (UUID, recusa em release, mensagem e `toString` sem o token), 9 testes, RED pelo `UnimplementedError`
- [x] GREEN
- [x] REFACTOR; `env/example.json` com o campo de exemplo e README atualizado

### Ativação do App Check (TDD)
- [x] RED: escolha do provedor (debug quando há token e o build não é release; Play Integrity no resto) como função pura testável (`core/app_check/app_check_attestation.dart`)
- [x] GREEN
- [x] RED: a ativação roda depois do `Firebase.initializeApp` e antes de qualquer uso do Firestore/Auth; uma falha no `activate` vai para o `report` e o app sobe (como o `bootstrapApp`) (`initializeWithAppCheck` e `androidProviderFor`, 6 testes)
- [x] GREEN
- [x] REFACTOR: composição só no `main.dart`
- [x] Redator de segredos: o token de debug (UUID do App Check) e o token do App Check não saem em log; RED/GREEN se o redator ainda não cobrir. RED de 3 testes; GREEN com `debug_?token` nos nomes e o `)` fechando o valor (`toString` de objeto). O token do App Check é JWT, já coberto

### Política 2.1 (guarda já existe em `test/docs/privacy_policy_test.dart`)
- [x] RED: a guarda "deve citar o App Check" fica vermelha quando o pacote entra no `pubspec` (confirmado no `flutter test`)
- [x] GREEN: seções 2, 3, 6 e 9 da política citam o App Check (Play Integrity e `firebaseappcheck.googleapis.com` na abertura, mesmo sem conta); versão 2.1 com vigência; resumo do Sobre se mudar. **Mudou:** a prova de rede mostrou que sem conta não há App Check; a 2.1 traz a seção 3.5 ligada à conta (execução de contrato), mais as seções 2, 4, 6, 7 e 9 e os termos do Google Cloud (BACKLOG da 033). Resumo do Sobre sem mudança, porque sem conta nada mudou
- [x] Publicar a 2.1 no Pages (cópia igual ao `docs/PRIVACIDADE.md`) antes de qualquer APK com App Check sair do desenvolvimento. Vigência 11 de dezembro de 2026; procedimento da 006 com o ok do usuário: clone novo, comentários tirados, gitleaks 8.30.1 (checksum do CI) sem vazamento, commit `0c3c8fa` com o e-mail noreply e a linha `Claude-Session` (decisão do usuário, item do BACKLOG da 033); Pages conferido no ar (2.1, seção 3.5, sem comentário interno)

### Console (usuário)
- [x] Registrar o app no App Check com Play Integrity (SHA-256 do app no Firebase). SHA-256 da chave de debug conferido com o `keytool`; TTL 1 h; `PLAY_RECOGNIZED` e `LICENSED` não exigidos; integridade mínima `Device integrity`
- [x] Cadastrar o token de debug do emulador
- [x] Restrição da chave de API: incluir a Firebase App Check API (decisão 011)
- [x] Métricas do App Check com só tráfego verificado; depois, enforcement no Firestore e no Auth. Firestore 6/6 e Auth 2/2 verificados; os dois **aplicados** em 2026-12-03
- [x] Tirar `localhost` dos domínios autorizados do Firebase Auth (feito pelo usuário em 2026-12-08)
- [x] Alerta de uso no Firebase (cota do Spark): política "Firestore perto da cota do Spark" no Cloud Monitoring (2026-12-11), criada pelo Claude no Chrome; canal de e-mail cadastrado pelo usuário. Leituras > 40 mil, gravações > 16 mil, exclusões > 16 mil em 1 dia; qualquer condição dispara. Preço da condição a partir de setembro de 2027 (decisão 023)

### Verificação
- [x] Emulador: login, Estante e listas funcionando com enforcement ligado e o token de debug; sem token, o Firestore recusa. `Pixel_9_Pro`: com o token, sair, entrar e Estante ok. Com um UUID não cadastrado (e `pm clear`, porque o comprovante de 1 h fica guardado e o `install -r` o mantinha), o servidor devolve `403 App attestation failed` e o login falha com "Algo deu errado"
- [x] Prova de rede sem conta: APK release x86_64 instalado limpo no `Pixel_9`, `adb emu network capture` na abertura (45 s) e navegando (Estante, Perfil, Descobrir, Detalhes): DNS e SNI só de `api.themoviedb.org` e `image.tmdb.org`. Sem conta, o SDK do App Check não atesta
- [ ] Prova de rede com conta (login no release): ver o Play Integrity e o App Check e conferir com a seção 3.5. **Movida para o PLANO (Fase 4) como portão do primeiro APK release**, com o ok do usuário: precisa de celular real
- [x] `security-auditor` (toca auth, rede e config). Sem crítico nem alto; **não aprovou** por causa de M1 e M2. gitleaks fora do PATH dele

### Achados do `security-auditor`
- [x] M1: o token de debug entrava no `libapp.so` do release se viesse no define (a trava só agia na execução). Corrigido: `kReleaseMode ? '' : String.fromEnvironment(...)` no `AppConfig`; `strings` com um UUID falso deu 0 no release e 1 no profile de controle. README e 023 corrigidos ("o build recusa" era falso)
- [x] M2: vigência da 2.1 retroativa (3 de dezembro). Corrigida para a data real da publicação no Pages, 11 de dezembro de 2026
- [x] B1: a 023 dizia que o redator mascara "o UUID"; ele só mascara com nome de campo. Texto corrigido
- [x] B2: falha no `activate` em release some sem telemetria. BACKLOG
- [x] B3: APK de profile tem o token e o provedor de debug. Registrado na 023 e no README
- [x] B4: "o atestado não leva o seu nome" virou "o app não põe no atestado o seu nome" na política
- [x] I3 e I6: um token por máquina, revogar token exposto, revisar a lista; tirar o SHA-256 de debug do App Check quando houver chave de release; repetir o teste negativo a cada atualização do SDK. Registrados na 023

## Decisões
- [023 — App Check do Firebase](../decisoes/023-app-check-do-firebase.md): Play Integrity em release com a configuração "Play e APK direto", debug com token fixo no `env/dev.json` (recusado em release) e enforcement depois das métricas

## Commits
- 278754f docs: decisão 023 sobre o App Check e log da sessão 034
- 774c8c2 fix: redator mascara o token de debug do App Check
- 7fe6a2a docs: política 2.1 com a verificação do App Check
- a502918 add: App Check do Firebase com Play Integrity e provedor de debug
- bcaeb31 docs: checklist da sessão 034 com o código e a prova de rede
- 1f3d766 docs: token de debug no logcat registrado na decisão 023
- 3b4d2e2 docs: enforcement do App Check aplicado e teste negativo no log
- bf1f9f3 fix: token de debug do App Check fora do binário release
- 268198c docs: achados do security-auditor da 034 na 023, na política e no log
- 94f1688 chore: exceção do gitleaks para o UUID fictício dos testes do App Check
- ebb391b docs: alerta de uso do Firestore registrado na 023 e no log
- 8161150 docs: política 2.1 publicada no Pages e prova de rede com conta no PLANO

Repositório de suporte: `0c3c8fa` (política 2.1).

## Notas
- Pixel_9 sem espaço (373 MB livres): o APK de debug (115 MB) e o de profile (50 MB) não instalam. Verificação no `Pixel_9_Pro` (2,3 GB livres), a pedido do usuário.
- Debug no `Pixel_9_Pro` com conta: Estante carregou, filme marcado apareceu, nenhum erro de App Check no log do app. O token que o SDK imprime no logcat é o do `env/dev.json` (conferido pelo usuário sem expor o valor).
- O SDK nativo imprime o token de debug no logcat em debug/profile; registrado na decisão 023.
- Fechamento (2026-12-11), equivalente local do CI (Actions travado): format sem mudança, `flutter analyze --fatal-infos` limpo, 2131 testes verdes, regras do Firestore 290/290, gitleaks 8.30.1 sem vazamento.
- Pendente: prova de rede com conta no release (PLANO, portão do primeiro APK release); B2 (telemetria de falha no `activate`) e erro genérico quando o App Check recusa, no BACKLOG.
