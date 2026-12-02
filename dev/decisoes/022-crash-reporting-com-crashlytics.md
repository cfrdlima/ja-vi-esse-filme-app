# 022 — Crash reporting com Firebase Crashlytics, opt-in e desligado por padrão

**Data**: 2026-12-01 · **Status**: aceita

## Contexto
A Fase 4 pede crash reporting. Hoje o reporter global (`logUnhandledError`) só faz `debugPrint` mascarado, e esse log aparece no logcat também em release. A política de privacidade traz um `A REVISAR` na seção 3.3 para o dia em que um serviço de crash reporting entrar. O app já usa o Firebase (decisões 010 e 011), no plano Spark, com o Google declarado como operador.

Respostas do usuário na abertura da sessão 032:
- o serviço é o Crashlytics;
- a coleta é **opt-in**: desligada por padrão e ligada por um switch no app.

O que a documentação do FlutterFire diz:
- o `firebase_crashlytics_collection_enabled=false` no manifest desliga a coleta automática, inclusive as falhas nativas;
- o `setCrashlyticsCollectionEnabled(bool)` grava a escolha, e ela vale nas próximas aberturas;
- desligar com `false` só vale **na próxima abertura do app**;
- com a coleta desligada, o SDK **guarda as falhas no aparelho** e as envia quando a coleta for ligada;
- os erros não fatais vão para o disco e saem com a próxima falha fatal ou na próxima abertura.

## Opções consideradas
1. **Crashlytics (`firebase_crashlytics`).** Mesmo projeto e mesmo operador já declarados, sem chave nova e grátis no Spark. Precisa incluir as APIs dele na restrição da chave (decisão 011) e um plugin Gradle.
2. **Sentry (`sentry_flutter`).** Tem o `beforeSend` para mascarar e não depende do Google, mas é mais um operador (EUA), com um DSN para configurar e uma cota grátis menor.
3. **Adiar.** O release ficaria sem visibilidade de falhas.

Sobre onde guardar o consentimento:
1. **No próprio Crashlytics** (`setCrashlyticsCollectionEnabled`, lido com `isCrashlyticsCollectionEnabled`). É uma fonte só, sem dependência nova.
2. **`shared_preferences` mais o Crashlytics.** São duas fontes que podem divergir.

## Decisão
- **Crashlytics**, com o `firebase_crashlytics` 6.1.0 (resolvido com o `firebase_core ^5.2.0`). O plugin Gradle `com.google.firebase.crashlytics` fica para o item do build release: ele só envia o mapping do R8, usado para ler as falhas Java e Kotlin, e os erros do Dart não precisam dele.
- **Opt-in:** o manifest traz `firebase_crashlytics_collection_enabled=false`. O switch "Enviar relatórios de erro" fica no Perfil, desligado por padrão, e funciona sem conta.
- **O consentimento fica guardado só no Crashlytics** (opção 1). O app não usa o `shared_preferences` para ele.
- **Nada coletado antes do consentimento é enviado.** Ao ligar, o app chama o `deleteUnsentReports()` antes do `setCrashlyticsCollectionEnabled(true)`. Ao desligar, chama o `setCrashlyticsCollectionEnabled(false)` e o `deleteUnsentReports()`.
- **Barreira no Dart:** o reporter só manda o erro ao Crashlytics se o consentimento estiver ligado naquele momento. Como desligar no SDK só vale na próxima abertura, essa barreira para os erros do Dart na hora, e o `deleteUnsentReports()` descarta o que ficou no disco.
- **O que é enviado:**
  - só a mensagem e a stack passadas pelo `redactSecrets`, nunca a exceção crua (o `toString()` dela pode levar URI, token ou e-mail);
  - sem `setUserIdentifier`, sem `uid`, e-mail, nome ou chave, e sem chaves e logs personalizados com dado pessoal;
  - os dados do aparelho que o SDK coleta sozinho (modelo, versão do Android, orientação, memória livre, Firebase Installation ID), descritos na política.
- **No release, o reporter não faz `debugPrint`.** O log local fica só em `kDebugMode`.
- Uma falha do próprio Crashlytics (ou o app sem o Firebase) não derruba o app nem cai em recursão no reporter.
- Os símbolos do build ofuscado (`--split-debug-info`, enviados com `firebase crashlytics:symbols:upload`) e o plugin Gradle ficam para o item do build release. Até lá, as stacks do Dart chegam legíveis, e as falhas Java e Kotlin chegam ofuscadas pelo R8.

## Consequências
- Dependência nova: o `firebase_crashlytics`. O `CLAUDE.md` (stack) passa a citá-lo.
- **Passo do usuário no Google Cloud, antes do primeiro build que envie:** incluir na restrição da chave (decisão 011) a Firebase Crashlytics API e a Firebase Installations API. Sem elas, o envio falha em silêncio.
- **Política de privacidade:**
  - a seção 3.3 descreve o Crashlytics: o que é enviado, o Google como operador, o processamento fora do Brasil, o switch e como revogar;
  - as seções 4 e 6 ganham a finalidade e a base legal (consentimento, art. 7º, I) e o operador;
  - sai o `A REVISAR`. A publicação continua presa ao portão da 2.0.
- Com o switch desligado, falha nenhuma chega ao console, então a visibilidade depende de quantos usuários ligarem.
- O `ErrorReporter` (`core/error`) continua sendo o único ponto de entrada. O Crashlytics entra num adaptador fino montado no `main.dart`, e os testes usam um fake.
- Formulário de Segurança dos dados do Play (`/revisar` da 032): declarar como coletados e **opcionais**, com a finalidade "Análise" (diagnóstico), sem compartilhamento (o Google é prestador de serviço) e criptografados em trânsito:
  - "Diagnóstico do app: registros de falhas";
  - "Diagnóstico do app: outros dados de diagnóstico" (memória, disco, root, versão do sistema);
  - "IDs do dispositivo ou outros IDs" (UUID de instalação do Crashlytics e ID de instalação do Firebase).
- **Desligar que falha** (`/revisar` da 032): o switch mostra ligado, porque o SDK segue com a escolha anterior para as falhas nativas e as próximas aberturas. O envio do Dart para na hora mesmo assim. A falha do `deleteUnsentReports` depois do `false` não conta como falha, porque com a coleta desligada nada sai.
- **Falhas nativas sem mascaramento:** o redator só cobre os erros do Dart. Uma falha Java/Kotlin (por exemplo, uma asserção interna do Firestore) vai com a mensagem do sistema e pode citar `users/<uid>/…`. A política diz isso.
- **ID de instalação do Firebase:** fica no Google até a instalação ser apagada pela API, e o app não a apaga. Apagar ao desligar pediria o `firebase_app_installations` (dependência nova, com decisão).
