# 024 — Assinatura de release com Play App Signing e chave de upload fora do git

**Data**: 2026-12-11 · **Status**: aceita; a parte do Play App Signing foi substituída pela [025](025-uso-da-familia-sem-loja.md): a chave de upload é a chave definitiva do app

## Contexto
O `android/app/build.gradle.kts` ainda assina o release com a chave de debug (`signingConfigs.getByName("debug")`, do template do Flutter). Hoje essa chave é a âncora do App Check (decisão 023: o SHA-256 dela está cadastrado, e a configuração "Play e APK direto" confere só o certificado) e da restrição da chave de API (decisão 011: SHA-1 de debug). Qualquer pessoa com a `~/.android/debug.keystore` desta máquina, ou com uma chave de debug que gere o mesmo certificado, assina um APK que o Google aceita como o app.

O item da Fase 4 também pede o build ofuscado (`--obfuscate --split-debug-info`) e, pela decisão 022, o plugin Gradle do Crashlytics (mapping do R8) e o envio dos símbolos do Dart.

Respostas do usuário na abertura da sessão 035:
- **Play App Signing**: a Google guarda a chave de assinatura do app, e o projeto guarda só a chave de upload;
- o plugin Gradle `com.google.firebase.crashlytics` entra como dependência.

O que a documentação diz (conferido em 2026-12-11):
- o Firebase CLI (11.9.0 ou mais novo; aqui, 14.12.1) envia os símbolos do Dart com `firebase crashlytics:symbols:upload --app=<App ID> <pasta do --split-debug-info>`, antes de a primeira falha do build chegar;
- o plugin Gradle do Crashlytics vai no `plugins` do módulo do app, junto com o `com.google.gms.google-services`. A versão atual no Maven do Google é a 3.0.8.

## Opções consideradas
Sobre a chave:
1. **Play App Signing com chave de upload.** Perder a chave de upload tem conserto: a Google troca a chave pelo Play Console. Custo: a chave que assina o APK da loja é da Google, e o SHA dela só aparece depois que o app existir no Play Console.
2. **Só a chave própria.** Um certificado só, nos dois canais. Custo: perder o arquivo ou a senha impede atualizar o app para sempre.

Sobre o build sem a chave:
1. **Falhar com erro explícito** quando um build release roda sem o `android/key.properties`.
2. **Cair na chave de debug**, como o template. Um APK assinado com a chave de debug sairia sem ninguém perceber.

## Decisão
- **Play App Signing** (opção 1). A chave gerada nesta sessão é a **chave de upload**. Ela assina:
  - o AAB enviado ao Play;
  - o APK direto de teste (decisão 023), que chega ao aparelho com o certificado de upload, e não o da Google.
- **Onde vive:** o keystore (`*.jks`) e o `android/key.properties` ficam fora do repositório. Os dois já estão no `.gitignore` e nas regras que o Claude não lê. O keystore fica fora da pasta do projeto, e o `key.properties` aponta para ele pelo caminho (`storeFile`). Cópia de segurança do keystore e da senha fora da máquina, em lugar escolhido pelo usuário. O Claude nunca lê, imprime nem copia nenhum dos dois. Ele só vê a saída do `keytool -list` (SHA-1 e SHA-256, que não são segredo).
- **Sem a chave, o build release falha** (opção 1), com mensagem que aponta o `key.properties`. Debug e profile continuam com a chave de debug: eles nunca saem da máquina (decisão 023). O CI não compila release e não precisa da chave.
- **Ofuscação:** o comando de build release do `CLAUDE.md` e do README passa a ter `--obfuscate --split-debug-info=build/symbols`. O `build/` já fica fora do git.
- **Crashlytics:** plugin Gradle `com.google.firebase.crashlytics` 3.0.8, que envia o mapping do R8 no build release. Os símbolos do Dart saem com o `firebase crashlytics:symbols:upload` depois de cada build release que for distribuído, com o App ID do `google-services.json` (não é segredo).
- **Certificados cadastrados no Google:**
  - agora: SHA-1 e SHA-256 da chave de upload no app do Firebase (o App Check usa a mesma lista de SHA-256) e só o SHA-1 na restrição da chave de API (decisão 011), que não aceita SHA-256;
  - quando o app existir no Play Console: o SHA-1 e o SHA-256 da chave de assinatura da Google, nos mesmos lugares;
  - o SHA-256 de debug sai do App Check (decisão 023). O desenvolvimento usa só o token de debug. O SHA-1 de debug fica no Firebase e na restrição da chave, porque o login do Google no `flutter run` depende dele.

## Consequências
- A chave de upload vira a âncora do APK direto: com ela, um APK reempacotado passa no App Check. Vazar a chave pede o reset da chave de upload no Play Console e a troca dos SHA nos três lugares.
- Enquanto o app não estiver no Play Console, não há como pedir o reset da chave de upload. Perder a chave antes disso significa uma chave nova e a troca dos SHA, sem perder usuários, porque não há versão publicada.
- O SHA-1 de debug continua aceito pelo login do Google e pela chave de API. Isso só vale para quem tem a chave de debug desta máquina, e o App Check sem o SHA-256 de debug recusa esse APK sem o token.
- Cada build release distribuído pede dois passos: guardar a pasta `build/symbols` daquela versão e enviar os símbolos. Sem os símbolos, as stacks do Dart chegam ilegíveis no console.
- Plugin Gradle novo no `settings.gradle.kts`. Se a versão dele não funcionar com o AGP 9, esta decisão é revista.
