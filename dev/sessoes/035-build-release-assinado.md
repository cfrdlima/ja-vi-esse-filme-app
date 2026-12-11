# Sessão 035 — Fase 4: build release ofuscado e assinado

**Data**: 2026-12-11 · **Branch**: `feature/035-build-release-assinado` · **Status**: aberta

## Objetivo
Sair com um APK release ofuscado (`--obfuscate --split-debug-info`) e assinado com chave de release própria, no lugar da de debug. Junto (decisões 011, 022 e 023): plugin Gradle do Crashlytics para o mapping do R8, envio dos símbolos do Dart, SHA-1/SHA-256 de release no Firebase, na restrição da chave e no App Check, e o SHA-256 de debug fora do App Check. Destrava a prova de rede com conta num celular real.

## Checklist

### Decisão (antes do código)
- [x] `/decisao` 024: onde vive a chave de release (keystore e `android/key.properties` fora do git, backup fora da máquina), Play App Signing ou chave própria, e o que acontece com o build sem `key.properties` (falha explícita, nunca cair na chave de debug)
- [x] Confirmar com o usuário a versão do plugin Gradle `com.google.firebase.crashlytics` (conferir na doc antes) e o uso do `firebase` CLI para os símbolos. **Ok** do usuário; Play App Signing; plugin 3.0.8 (Maven do Google), `firebase` CLI 14.12.1 já instalado

### Guarda do build (TDD, `test/docs/`)
- [ ] RED: teste que lê o `android/app/build.gradle.kts` e falha se o `release` usar `signingConfigs.getByName("debug")`
- [ ] GREEN: `signingConfig` de release lendo o `key.properties`, com erro claro quando ele faltar em build release
- [ ] RED: teste que falha se o comando `flutter build apk` do `CLAUDE.md` e do README não tiver `--obfuscate --split-debug-info=build/symbols`
- [ ] GREEN: comandos atualizados (com as aspas no `APP_VERSION`, item do BACKLOG)
- [ ] REFACTOR

### Crashlytics (decisão 022)
- [ ] Plugin Gradle `com.google.firebase.crashlytics` no `settings.gradle.kts` e no `app/build.gradle.kts` (mapping do R8)
- [ ] Procedimento de envio dos símbolos do Dart (`firebase crashlytics:symbols:upload`) documentado no README; `build/symbols` fora do git

### Console (usuário)
- [ ] Gerar a keystore de release (o usuário roda o `keytool`; o Claude não lê o `.jks` nem o `key.properties`)
- [ ] SHA-1 e SHA-256 de release no app do Firebase e na restrição da chave (decisão 011); `google-services.json` regenerado se mudar
- [ ] SHA-256 de release no App Check e o de debug retirado (decisão 023); o desenvolvimento segue com o token de debug

### Verificação
- [ ] `flutter build apk` release com os flags; `apksigner verify --print-certs` mostra o certificado de release, não o de debug
- [ ] `strings` no `libapp.so`: nomes de classe Dart ofuscados e nenhum UUID de debug
- [ ] Emulador: APK release instalado limpo, login, Estante e listas com o enforcement ligado (Play Integrity no emulador pode falhar; registrar)
- [ ] Falha forçada com o switch ligado chega ao Crashlytics simbolizada (Dart) e com o mapping (nativa, se viável)
- [ ] `security-auditor` (toca build, assinatura e config)

## Decisões
- [024 — Assinatura de release](../decisoes/024-assinatura-de-release.md): Play App Signing com chave de upload fora do git, build release falha sem o `key.properties`, plugin do Crashlytics 3.0.8 e o SHA-256 de debug fora do App Check

## Commits

## Notas
