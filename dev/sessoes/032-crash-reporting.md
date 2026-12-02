# Sessão 032 — Fase 4: crash reporting com Crashlytics (opt-in)

**Data**: 2026-12-01 · **Branch**: `feature/032-crash-reporting` · **Status**: aberta

## Objetivo
Enviar os erros não tratados ao Firebase Crashlytics, só com o consentimento do usuário (desligado por padrão, switch no Perfil, funcionando sem conta). O reporter do release deixa de usar o `debugPrint`, o que vai ao Crashlytics passa pelo redator de segredos e a política de privacidade descreve o serviço.

## Checklist
### Preparação
- [x] Conferir no pub.dev/Context7 a versão do `firebase_crashlytics` compatível com `firebase_core ^5.2.0` e o minSdk 24, o plugin Gradle `com.google.firebase.crashlytics` e como a coleta desligada no manifest guarda ou descarta relatórios pendentes. **Feito:** 6.1.0; com a coleta desligada o SDK guarda as falhas e as envia ao ligar; desligar só vale na próxima abertura
- [x] Decisão 022 (`/decisao`): Crashlytics, opt-in, onde o consentimento persiste (o próprio `setCrashlyticsCollectionEnabled`, que persiste entre aberturas, ou `shared_preferences`), o que é enviado (sem `setUserIdentifier`, sem `uid`, e-mail ou chave) e o descarte dos relatórios pendentes ao ligar
- [ ] Usuário: incluir as APIs do Crashlytics e do Firebase Installations na restrição da chave do Google Cloud (decisão 011) antes do primeiro build que envie
- [ ] Consultar a `ui-ux-pro-max` (stack Flutter) sobre o switch de consentimento no Perfil

### Domínio e reporter (RED/GREEN/REFACTOR)
- [ ] RED/GREEN: contrato de consentimento (ler e gravar) com fake em `test/helpers/`
- [ ] RED/GREEN: reporter do release manda o erro ao serviço só com o consentimento ligado
- [ ] RED/GREEN: o que vai ao serviço passa pelo `redactSecrets` (mensagem e stack), sem a exceção crua
- [ ] RED/GREEN: `debugPrint` só em `kDebugMode`; no release, nenhum log local
- [ ] RED/GREEN: erro do `FlutterError.onError` como fatal ou não fatal conforme a origem; falha do próprio Crashlytics não derruba o app
- [ ] REFACTOR

### Data e composição
- [ ] Adaptador fino sobre o `FirebaseCrashlytics` (sem lógica), montado no `main.dart`; sem Firebase, o reporter só registra local
- [ ] Manifest com `firebase_crashlytics_collection_enabled=false` (teste em `test/android/manifest_test.dart`) e o plugin Gradle

### UI (tela-4-estados)
- [ ] RED/GREEN: switch "Enviar relatórios de erro" no Perfil, desligado por padrão, com texto explicando o que é enviado e link para a política
- [ ] RED/GREEN: ligar e desligar chamam o consentimento; erro ao gravar mostra aviso com "tentar de novo"
- [ ] Acessibilidade: `Semantics`, alvo ≥ 48dp, fonte 2x em 320dp (`test/helpers/accessibility.dart`)

### Política e documentos
- [ ] `docs/PRIVACIDADE.md` seção 3.3 sem o `A REVISAR`, e as seções 4 e 6 com o Crashlytics (dados do aparelho, país, base legal: consentimento, como revogar)
- [ ] `CLAUDE.md` (stack) com o `firebase_crashlytics`

### Fechamento
- [ ] Verificação no emulador: switch no Perfil e um erro de teste chegando ao console só com o switch ligado
- [ ] `flutter analyze` limpo e `flutter test` verde
- [ ] `/revisar` (`code-reviewer` e `security-auditor`: toca rede, manifest e dados enviados a terceiro)

## Decisões
- [022 — Crash reporting com Firebase Crashlytics, opt-in e desligado por padrão](../decisoes/022-crash-reporting-com-crashlytics.md)

## Commits

## Notas
