# Sessão 035 — Fase 4: build release ofuscado e assinado

**Data**: 2026-12-11 · **Branch**: `feature/035-build-release-assinado` · **Status**: fechada (2026-12-15)

## Objetivo
Sair com um APK release ofuscado (`--obfuscate --split-debug-info`) e assinado com chave de release própria, no lugar da de debug. Junto (decisões 011, 022 e 023): plugin Gradle do Crashlytics para o mapping do R8, envio dos símbolos do Dart, SHA-1/SHA-256 de release no Firebase, na restrição da chave e no App Check, e o SHA-256 de debug fora do App Check. Destrava a prova de rede com conta num celular real.

## Checklist

### Decisão (antes do código)
- [x] `/decisao` 024: onde vive a chave de release (keystore e `android/key.properties` fora do git, backup fora da máquina), Play App Signing ou chave própria, e o que acontece com o build sem `key.properties` (falha explícita, nunca cair na chave de debug)
- [x] Confirmar com o usuário a versão do plugin Gradle `com.google.firebase.crashlytics` (conferir na doc antes) e o uso do `firebase` CLI para os símbolos. **Ok** do usuário; Play App Signing; plugin 3.0.8 (Maven do Google), `firebase` CLI 14.12.1 já instalado

### Guarda do build (TDD, `test/docs/`)
- [x] RED: teste que lê o `android/app/build.gradle.kts` e falha se o `release` usar `signingConfigs.getByName("debug")` (3 testes em `test/docs/release_build_test.dart`)
- [x] GREEN: `signingConfig` de release lendo o `key.properties`, com erro claro quando ele faltar em build release. Conferido: release sem a chave falha no `preReleaseBuild` com a mensagem; debug e profile compilam
- [x] RED: teste que falha se o comando `flutter build apk` do `CLAUDE.md` e do README não tiver `--obfuscate --split-debug-info=build/symbols`
- [x] GREEN: comandos atualizados (com as aspas no `APP_VERSION`, item do BACKLOG); README ganhou a seção "Build release"
- [x] REFACTOR (nada a limpar)

### Crashlytics (decisão 022)
- [x] Plugin Gradle `com.google.firebase.crashlytics` no `settings.gradle.kts` e no `app/build.gradle.kts` (mapping do R8)
- [x] Procedimento de envio dos símbolos do Dart (`firebase crashlytics:symbols:upload`) documentado no README; `build/symbols` fora do git

### Console (usuário)
- [x] Gerar a keystore de release (o usuário roda o `keytool`; o Claude não lê o `.jks` nem o `key.properties`). A primeira chave teve a senha perdida antes de qualquer cadastro e foi refeita em 2026-12-15, com `CN=xbtechnologies, C=BR`
- [x] SHA-1 e SHA-256 de release no app do Firebase e na restrição da chave (decisão 011); `google-services.json` regenerado se mudar. Feito pelo Claude no Chrome, com o ok do usuário, em 2026-12-15: na restrição da chave entra só o SHA-1; o `google-services.json` ganhou o cliente OAuth do certificado novo, com a mesma chave de API
- [x] SHA-256 de release no App Check e o de debug retirado (decisão 023); o desenvolvimento segue com o token de debug. Retirado em 2026-12-15 pelo Claude no Chrome, com o ok do usuário, e conferido no app do Firebase e no App Check; o SHA-1 de debug ficou

### Verificação
- [x] `flutter build apk` release com os flags; `apksigner verify --print-certs` mostra o certificado de release, não o de debug. SHA-1 e SHA-256 iguais aos do `keytool -list`. Build de conferência com o `env/dev.json`, porque o `env/prod.json` ainda não existe na máquina
- [x] `strings` no `libapp.so`: nomes de classe Dart ofuscados e nenhum UUID de debug (0 e 0 nas três ABIs, por amostra de quatro nomes de classe)
- [x] APK release instalado limpo, login, Estante e listas com o enforcement ligado. **Mudou:** feito num celular real (Galaxy SM-S931B, Android 17, arm64) no lugar do emulador, com o `env/prod.json`; o usuário fez o login e confirmou que deu tudo certo em 2026-12-15
- [x] Falha forçada com o switch ligado chega ao Crashlytics simbolizada (Dart) e com o mapping (nativa, se viável). Conferido no console em 2026-12-15: o erro do Dart com nome de função, arquivo e linha, e a queda nativa (`b2.a` no logcat) como `FlutterFirebaseCrashlyticsPlugin.java:82`. Feito com um APK à parte, de entrada fora do repositório, trocado depois pelo release normal
- [x] `security-auditor` (toca build, assinatura e config). **Aprovado**, sem crítico, alto nem médio
  - [x] B1: o build aceita qualquer keystore válida. README com a conferência do certificado pelo `apksigner`, com teste (RED/GREEN)
  - [x] B2: o APK de teste e o mapping dele sobravam em `build/`. Build release refeito por cima, com o certificado conferido
  - [x] I2 e I5: só o SHA-1 na restrição da chave (README e 024 corrigidos); `*.p12` e `*.pfx` no `.gitignore`
  - I3 e I6 no BACKLOG; I1, I4 e I7 sem ação nova

## Decisões
- [024 — Assinatura de release](../decisoes/024-assinatura-de-release.md): Play App Signing com chave de upload fora do git, build release falha sem o `key.properties`, plugin do Crashlytics 3.0.8 e o SHA-256 de debug fora do App Check

## Commits
- 5f435ce docs: decisão 024 sobre a assinatura de release e log da sessão 035
- 24fce9f add: assinatura de release pelo key.properties, sem cair na chave de debug
- a5d29a2 docs: comando de build release ofuscado e passo a passo da chave de upload
- 255897b add: plugin Gradle do Crashlytics para o mapping do R8
- 7ba7534 docs: chave de upload e build release conferidos no log da sessão 035
- 1a107ea chore: google-services.json com o certificado de upload
- 5862a69 docs: login no release com o App Check conferido em celular real
- 6a9d82b docs: simbolização do Crashlytics conferida no release
- f0447f6 docs: SHA-256 de debug fora do App Check
- 926f9ec fix: achados do security-auditor da 035 no README, na 024 e no .gitignore

## Notas
- Certificado de upload (não é segredo): SHA-1 `E0:56:A2:1C:6F:B6:4A:B1:A9:0D:FB:88:7D:12:C7:13:19:19:C8:4A`, SHA-256 `3B:C1:B9:B3:6A:B2:85:EC:36:F3:B3:1D:A6:12:9E:AB:49:AD:29:34:D2:C8:5A:41:91:8B:C9:B1:62:D8:2A:66`.
- `env/prod.json` criado e preenchido pelo usuário em 2026-12-15.
- O App Check usa a mesma lista de SHA-256 do app no Firebase: o de upload apareceu lá sozinho, e o de debug, excluído nas configurações do app, sumiu do App Check.
- O `firebase crashlytics:symbols:upload` funcionou com o CLI logado numa conta sem acesso ao projeto. Ele cria a pasta `.crashlytics/` na raiz, agora no `.gitignore`.
- Os dois problemas de teste ficaram abertos no Crashlytics ("teste de simbolizacao da sessao 035" e `FlutterFirebaseCrashlyticsPlugin.crash`) e podem ser fechados no console.
- Fechamento (2026-12-15), equivalente local do CI (Actions travado): format sem mudança, `flutter analyze --fatal-infos` limpo, 2141 testes verdes, regras do Firestore 290/290 e gitleaks 8.30.0 sem vazamento.
- Pendente: conferir o login no `flutter run` (token de debug) depois da retirada do SHA-256 de debug; a prova de rede com conta (PLANO) antes de distribuir qualquer APK; a cópia do keystore e da senha fora da máquina, com o usuário.
