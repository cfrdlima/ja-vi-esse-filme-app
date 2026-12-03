# Sessão 032 — Fase 4: crash reporting com Crashlytics (opt-in)

**Data**: 2026-12-01 · **Branch**: `feature/032-crash-reporting` · **Status**: fechada

## Objetivo
Enviar os erros não tratados ao Firebase Crashlytics, só com o consentimento do usuário (desligado por padrão, switch no Perfil, funcionando sem conta). O reporter do release deixa de usar o `debugPrint`, o que vai ao Crashlytics passa pelo redator de segredos e a política de privacidade descreve o serviço.

## Checklist
### Preparação
- [x] Conferir no pub.dev/Context7 a versão do `firebase_crashlytics` compatível com `firebase_core ^5.2.0` e o minSdk 24, o plugin Gradle `com.google.firebase.crashlytics` e como a coleta desligada no manifest guarda ou descarta relatórios pendentes. **Feito:** 6.1.0; com a coleta desligada o SDK guarda as falhas e as envia ao ligar; desligar só vale na próxima abertura
- [x] Decisão 022 (`/decisao`): Crashlytics, opt-in, onde o consentimento persiste (o próprio `setCrashlyticsCollectionEnabled`, que persiste entre aberturas, ou `shared_preferences`), o que é enviado (sem `setUserIdentifier`, sem `uid`, e-mail ou chave) e o descarte dos relatórios pendentes ao ligar
- [x] Usuário: incluir as APIs do Crashlytics e do Firebase Installations na restrição da chave do Google Cloud (decisão 011) antes do primeiro build que envie. **Feito** em 2026-12-03, no projeto `ja-vi-esse-filme` (cinco APIs na chave)
- [x] Consultar a `ui-ux-pro-max` (stack Flutter) sobre o switch de consentimento no Perfil. **Feito:** sem resultado no banco (`ux` "toggle switch settings consent" e "toggle"; stack "switch toggle semantics" só o `Semantics` genérico); fallback das pro-rules, registrado no `perfil.md`

### Domínio e reporter (RED/GREEN/REFACTOR)
- [x] RED/GREEN: contrato de consentimento (`enable`/`disable`, sem flag booleana) com fake em `test/helpers/`
- [x] RED/GREEN: `ReportUnhandledError` manda o erro ao serviço só com o consentimento ligado
- [x] RED/GREEN: o que vai ao serviço passa pelo redator (mensagem e stack), sem a exceção crua. O redator entra injetado, porque o `domain_purity_test` não deixa o domínio importar `core/` além das falhas
- [x] RED/GREEN: `localErrorLog` (`debugPrint` só em `kDebugMode`) e `reportToAll`
- [x] RED/GREEN: falha do próprio Crashlytics não volta ao reporter. Todo erro que chega ao reporter escapou do app, então vai como fatal (enviado na hora), sem distinguir a origem
- [x] REFACTOR

### Data e composição
- [x] `CrashlyticsReportingRepository` (descarta os pendentes antes de ligar; desligar vale na hora em memória) e `FirebaseCrashlyticsSdkGateway` fino, montados no `main.dart`; sem Firebase, `UnavailableCrashReportingRepository`
- [x] Manifest com `firebase_crashlytics_collection_enabled=false` (teste em `test/android/manifest_test.dart`). O plugin Gradle ficou para o build release (decisão 022)

### UI (tela-4-estados)
- [x] RED/GREEN: switch "Enviar relatórios de erro" no Perfil, desligado por padrão, com texto explicando o que é enviado e apontando a política em Sobre o app (sem link próprio)
- [x] RED/GREEN: ligar e desligar chamam o consentimento; gravando bloqueia o toque; erro ao gravar mostra aviso com "tentar de novo"
- [x] Acessibilidade: fonte normal e 2x em 320dp, com e sem o erro (`expectAccessible`). Testes antigos do Perfil e do router passaram a rolar até "Sobre" e "Excluir conta"

### Política e documentos
- [x] `docs/PRIVACIDADE.md` seção 3.3 sem o `A REVISAR`, e as seções 4 e 6 com o Crashlytics (dados do aparelho, país, base legal: consentimento, como revogar). Fonte: firebase.google.com/support/privacy (90 dias, serviço global)
- [x] `CLAUDE.md` (stack e segurança) com o `firebase_crashlytics`

### Fechamento
- [x] Verificação no emulador: switch no Perfil e um erro de teste chegando ao console só com o switch ligado. **Feito** em 2026-12-03 no `Pixel_9`, build `--profile`, com um `Timer` temporário lançando `StateError` a cada 30 s (fora do commit, já desfeito):
  - desligado (padrão): `Sessions SDK disabled through data collection. Events will not be sent.`, sem nenhuma requisição ao Crashlytics;
  - ligado: `automatic data collection ENABLED by API` persistiu na reabertura, settings vieram do servidor (a chave aceita as APIs novas) e `teste-032 crashlytics #1` saiu para `crashlyticsreports-pa.googleapis.com` com `Status Code: 200`;
  - desligado de novo: `DISABLED by API`, e em 70 s (dois erros) nada foi tratado nem enviado (barreira do Dart);
  - manifest mesclado: nenhuma permissão nova; o Crashlytics só repete o `ACCESS_NETWORK_STATE`, que o `firebase-auth` já trazia;
  - console do Firebase (conferido pelo usuário): 1 evento, 1 usuário, `FlutterError - Bad state: teste-032 crashlytics #1` em `main.<fn>.<fn>`, versão 0.1.0. Só o erro com o switch ligado chegou
  - não verificado: falha nativa anterior ao consentimento (exigiria código nativo temporário). Coberto pelos testes do `deleteUnsentReports` antes de ligar
- [x] `flutter analyze` limpo e `flutter test` verde. **CI local** (Actions travado): `dart format` sem mudança, `pub get --enforce-lockfile`, l10n em dia, `flutter analyze --fatal-infos` sem issues, `flutter test` com `+2107: All tests passed!`, gitleaks 8.30.1 (checksum do workflow) com `no leaks found` no histórico. O modo `dir` acha a chave só em arquivos ignorados (`env/dev.json`, `.dart_tool/`, `build/`). Regras do Firestore não rodadas: sessão sem mudança nelas
- [x] `/revisar` (`code-reviewer` e `security-auditor`: toca rede, manifest e dados enviados a terceiro). **Feito:** sem bloqueante; aceitos os importantes 1 a 6 e as sugestões 7, 8, 9 e 12 (abaixo); o resto foi para o BACKLOG

### Achados do `/revisar` (aceitos pelo usuário)
- [x] Teste do Perfil dentro do `for` dos estados chamando `reach` (`profile_screen_test.dart:787`)
- [x] Desligar que falha: o switch mostra ligado (o SDK continua ligado); a falha do `deleteUnsentReports` depois do `false` não conta como falha
- [x] Texto do switch avisando que o Google processa os dados fora do Brasil (art. 33, VIII)
- [x] Política: prazo do ID de instalação do Firebase separado dos 90 dias
- [x] Política: o mascaramento cobre os erros do Dart; falhas nativas vão com a mensagem do sistema
- [x] Decisão 022: categorias do formulário de Segurança dos dados do Play
- [x] `ReportUnhandledError` com `Future.sync` (erro síncrono do `record`)
- [x] Notifier sem `notifyListeners` depois do `dispose`
- [x] Notifier trata qualquer erro como falha ao gravar (não trava em "gravando")
- [x] Switch depois do "Sobre o app" (atribuição ao TMDB e política na dobra), sem as rolagens nos testes do router e do `main`

Não aceitos agora (sugestões 10, 11, 13 a 18 do `/revisar`): flag `debugMode` do `localErrorLog`, fatal vs não fatal, `reportError` do Auth só local, nome do teste do provider, redator de `users/<uid>` e `query=`, guarda temporária das falhas nativas na política, nota da chave `FLUTTER_ERROR_EXCEPTION`. As checagens no emulador (sem tráfego antes do opt-in, falha nativa anterior não chega, manifest mesclado) entram na verificação

## Decisões
- [022 — Crash reporting com Firebase Crashlytics, opt-in e desligado por padrão](../decisoes/022-crash-reporting-com-crashlytics.md)

## Commits
```
f563403 docs: teste do Crashlytics conferido no console
e4a3159 docs: verificação do Crashlytics no emulador
9e29fcd docs: chave restrita com as APIs do Crashlytics e do Installations
6b98884 docs: achados do /revisar da sessão 032
3c73122 docs: política e decisão 022 com o mascaramento só do Dart, o prazo do ID de instalação e o formulário do Play
69ebe61 fix: switch avisa que o Google pode processar os relatórios fora do Brasil
ca0f890 test: switch avisa que os relatórios saem do Brasil
aad1066 fix: switch de relatórios de erro depois do Sobre o app
55bd4e1 test: entrada Sobre o app antes do switch de relatórios de erro
58ae638 fix: switch ligado quando a revogação falha, envio protegido de erro síncrono e notifier seguro após dispose
0817d1a test: revogação que falha, erro inesperado, dispose e falha síncrona do envio
196d41d test: switch de relatórios de erro conferido em cada estado da conta
123618c docs: checklist da sessão 032
432ddf6 docs: Crashlytics opt-in na política de privacidade e no CLAUDE.md
fb74a5e add: switch de relatórios de erro no Perfil
de0fea8 test: switch de relatórios de erro no Perfil, com ou sem conta
3970e81 add: switch de relatórios de erro com o erro e o tentar de novo
1166d47 test: switch de relatórios de erro com o erro e o tentar de novo
f67350d add: estado do switch de relatórios de erro
7232b6f test: estado do switch de relatórios de erro
7593d6c add: erros não tratados vão ao Crashlytics com consentimento e log local só em debug
33a2a0f test: relatórios de erro compostos conforme o Firebase
5cf82ee add: coleta do Crashlytics desligada até o consentimento
73bb784 test: coleta do Crashlytics desligada no manifest
2d5b824 add: relatórios desligados sem o Firebase e gateway do Crashlytics
a6e5c6d test: relatórios de erro desligados sem o Firebase
a2f2d8c add: firebase_crashlytics e repositório do consentimento sobre o SDK
df5517f test: consentimento do Crashlytics e descarte do que ficou no aparelho
ef060dd add: log local só em debug e reporters combinados
07ec145 test: log local só em debug e erro repassado a todos os reporters
260d84e add: caso de uso que envia o erro não tratado com consentimento
2926b54 test: envio de erro só com consentimento e mascarado
98a0c89 docs: abre sessão 032 com a decisão 022 (Crashlytics opt-in)
```
(mais o `docs: fecha sessão 032`)

## Notas
- Pendente do usuário: fechar no console o problema `teste-032 crashlytics #1`; o projeto `ja-vi-esse-filme-515013` no Google Cloud não é usado pelo app (conferir se pode ser apagado)
- Pendente no build release: plugin Gradle do Crashlytics, símbolos do Dart e formulário do Play (PLANO)
- Não verificado no emulador: falha nativa anterior ao consentimento (coberta pelos testes do `deleteUnsentReports`)
- Emulador: o `Medium_Phone` não tinha espaço para o APK de debug; no `Pixel_9` foi desinstalado o `me.join.joinme_app` (com o ok do usuário) e usado o build `--profile` (50 MB)
