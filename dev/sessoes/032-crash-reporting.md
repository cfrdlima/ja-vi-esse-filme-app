# Sessão 032 — Fase 4: crash reporting com Crashlytics (opt-in)

**Data**: 2026-12-01 · **Branch**: `feature/032-crash-reporting` · **Status**: aberta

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
- [ ] `flutter analyze` limpo e `flutter test` verde
- [ ] `/revisar` (`code-reviewer` e `security-auditor`: toca rede, manifest e dados enviados a terceiro)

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

## Notas
- Emulador: o `Medium_Phone` não tinha espaço para o APK de debug; no `Pixel_9` foi desinstalado o `me.join.joinme_app` (com o ok do usuário) e usado o build `--profile` (50 MB)
