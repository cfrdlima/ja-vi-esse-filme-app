# Já vi este filme ?

[![CI](https://github.com/cfrdlima/ja-vi-esse-filme-app/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/cfrdlima/ja-vi-esse-filme-app/actions/workflows/ci.yml)

App Android, em Flutter, para cinéfilos: busque filmes, veja sinopse, elenco e trailers, marque o que **já viu**, guarde favoritos e monte listas próprias. Os dados vêm da [API do TMDB](https://developer.themoviedb.org/).

> Em desenvolvimento. O roadmap está em [`dev/PLANO.md`](dev/PLANO.md).

É a reescrita, com TDD e Clean Architecture, do projeto web [`cfrdlima/Ja-vi-esse-filme`](https://github.com/cfrdlima/Ja-vi-esse-filme).

## Stack

Flutter 3.47 (Material 3, tema escuro), `http`, `go_router`, `provider`, `cached_network_image` e `url_launcher`. A conta e as listas do usuário vão usar o Firebase (Auth com o Google e Firestore), conforme a decisão 010. A arquitetura é Clean Architecture por feature (`lib/features/<feature>/{domain,data,presentation}`).

## Como rodar

1. Instale o Flutter 3.47 e o Android SDK.
2. Em [themoviedb.org/settings/api](https://www.themoviedb.org/settings/api), copie o **API Read Access Token** (não a "API Key" v3). O app o envia no header `Authorization: Bearer` (decisão 001).
3. Copie `env/example.json` para `env/dev.json` e preencha `TMDB_READ_ACCESS_TOKEN`. O arquivo é ignorado pelo git; nunca o commite.
   - `APP_CHECK_DEBUG_TOKEN` (opcional) é o token de debug do App Check, um UUID cadastrado no console do Firebase (Security › App Check › Apps › Manage debug tokens). Vazio, o SDK gera um e o mostra no logcat. Ele dá acesso ao backend a partir de qualquer aparelho: só no `env/dev.json`, nunca no `prod.json`. No build release o valor é descartado na compilação e não entra no APK (decisão 023). Um APK de debug ou profile leva o token dentro: não compartilhe esses APKs.
4. Rode:

```bash
flutter pub get
flutter run --dart-define-from-file=env/dev.json \
  --dart-define=APP_VERSION="$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml)"
```

O `APP_VERSION` leva a versão do `pubspec.yaml` para a tela "Sobre". Sem ele, o app roda e a tela só não mostra a versão.

## Desenvolvimento

```bash
flutter analyze   # deve ficar sem issues
flutter test      # todos os testes
dart format lib/ test/
```

As regras do Firestore (`firestore.rules`) têm testes próprios no Emulator Suite, em `firestore/` (decisão 012). Pedem Node 22 e um JDK 21 ou mais no `JAVA_HOME`:

```bash
cd firestore
npm ci --ignore-scripts
npm test          # sobe o emulador com o projeto demo- e roda os testes
```

O [CI](.github/workflows/ci.yml) roda em push na `main` e em pull requests, com o Flutter 3.47.3. Ele confere o `dart format`, o `flutter analyze --fatal-infos` e o `flutter test`, roda os testes das regras do Firestore no emulador e o `gitleaks` em todo o histórico. Não usa nenhum secret: os testes rodam sem `env/*.json`.

Convenções, TDD e regras de segurança: [`CLAUDE.md`](CLAUDE.md). Design: [`design-system/ja-vi-esse-filme/MASTER.md`](design-system/ja-vi-esse-filme/MASTER.md) e [`docs/DESIGN.md`](docs/DESIGN.md). Decisões: [`dev/decisoes/`](dev/decisoes/).

## Build release

O release é assinado com a **chave de upload** (decisão 024), que é a chave definitiva do app, porque ele não está em loja (decisão 025): se ela se perder, não há como atualizar o app sem desinstalar. Sem ela, o build release falha de propósito; debug e profile usam a chave de debug e nunca saem da máquina.

1. Gere a chave uma vez, **fora da pasta do projeto**, e guarde uma cópia do arquivo e da senha fora da máquina:

   ```bash
   keytool -genkeypair -v -keystore ~/chaves/ja-vi-esse-filme-upload.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Crie `android/key.properties` (ignorado pelo git; nunca o commite):

   ```properties
   storeFile=/caminho/absoluto/para/ja-vi-esse-filme-upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```

3. Cadastre o SHA-1 e o SHA-256 da chave (`keytool -list -v -keystore <arquivo> -alias upload`) no app do Firebase (o App Check usa a mesma lista de SHA-256) e só o SHA-1 na restrição da chave de API (decisões 011, 023 e 024).
4. Compile com o `env/prod.json`:

```bash
flutter build apk --dart-define-from-file=env/prod.json \
  --dart-define=APP_VERSION="$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml)" \
  --obfuscate --split-debug-info=build/symbols
```

5. Confira o certificado do APK. O Gradle só garante que o `key.properties` existe, não que a chave é a certa:

```bash
"$ANDROID_HOME"/build-tools/36.0.0/apksigner verify --print-certs \
  build/app/outputs/flutter-apk/app-release.apk
```

O SHA-256 tem que ser o da chave de upload: `3bc1b9b36ab285ec36f3b31da6129eab49ad2934d2c85a41918bc9b162d82a66`.

6. Antes de distribuir o APK, envie os símbolos do Dart ao Crashlytics e guarde a pasta `build/symbols` daquela versão. Sem eles, as stacks chegam ilegíveis (decisão 022). O App ID é o `mobilesdk_app_id` do `google-services.json`, que não é segredo:

```bash
firebase crashlytics:symbols:upload \
  --app="$(grep -o '"mobilesdk_app_id": *"[^"]*"' android/app/google-services.json | cut -d'"' -f4)" \
  build/symbols
```

O mapping do R8 (falhas Java e Kotlin) sai sozinho no build, pelo plugin Gradle do Crashlytics.

## Atribuição

Este produto usa a API do TMDB, mas não é endossado nem certificado pelo TMDB.

As fontes Playfair Display e Inter são distribuídas sob a SIL Open Font License (veja `assets/fonts/`).
