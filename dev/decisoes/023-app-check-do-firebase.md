# 023 — App Check do Firebase: Play Integrity em release, debug com token fixo, enforcement depois das métricas

**Data**: 2026-12-03 · **Status**: aceita

## Contexto
A chave de API do Firebase vai dentro do APK e está pública no GitHub (decisão 011). Até hoje, a única barreira contra um cliente falso são as regras do Firestore, e elas não contam documentos. No plano Spark, qualquer conta Google esgota em minutos a cota diária (20 mil escritas, 20 mil exclusões e 50 mil leituras), e o app cai para todos. A sessão 021 (`security-auditor`) fez do App Check o portão de release de qualquer APK com login, e não só da loja. As decisões 010, 011 e 019 já o deixaram para a Fase 4.

A documentação do Firebase (lida em 2026-12-03) diz:
- o provedor Play Integrity serve para app publicado na Play, fora dela ou nos dois. Por padrão, o App Check exige o selo `PLAY_RECOGNIZED`, que um APK instalado por fora não recebe. Os requisitos são ajustados por app no console (App Check › Apps);
- para os dois canais, a configuração indicada é o `PLAY_RECOGNIZED` dispensado e a integridade mínima do aparelho em `Device integrity`. A configuração "só Play" exige o `PLAY_RECOGNIZED` e o `LICENSED`;
- o registro pede o SHA-256 do certificado de assinatura. A Play exige ainda vincular o projeto do Cloud no Play Console (Play Integrity API);
- o Play Integrity tem uma cota diária de 10 mil chamadas no nível Standard. O token do App Check dura 1 hora por padrão (de 30 minutos a 7 dias) e é renovado na metade do prazo;
- o enforcement do Authentication está em **Preview**. Com o enforcement ligado, toda requisição não verificada é recusada, e o efeito leva até 15 minutos. A doc pede para olhar as métricas (Verified, Outdated client, Unknown origin, Invalid) antes de ligar, porque o enforcement quebra versões sem o SDK;
- o token de debug, junto com um build de debug, dá acesso ao backend a partir de qualquer aparelho. Ele não pode ir para um repositório público nem para um build de produção, e se vazar deve ser apagado no console na hora.

O plugin `firebase_app_check` 0.5.2 traz no Android o `firebase-appcheck-debug` como `implementation`, ou seja, também no release. Quem escolhe o provedor é o Dart, no `activate`.

Respostas do usuário na sessão 034:
- o APK com login vai **pela Play e também como APK direto** (para teste);
- o token de debug é **fixo, no `env/dev.json`**.

## Opções consideradas
Sobre a configuração do Play Integrity:
1. **Play e APK direto:** `PLAY_RECOGNIZED` dispensado e `Device integrity` como mínimo. Funciona nos dois canais. Custo: sem o selo da Play, o que recusa um APK reempacotado é só a conferência do certificado de assinatura com o SHA-256 cadastrado, e a chave de assinatura passa a ser a âncora.
2. **Só Play:** `PLAY_RECOGNIZED` e `LICENSED` exigidos. Proteção mais forte, mas um APK instalado por fora perde a conta quando o enforcement for ligado, e o vínculo no Play Console só existe depois que o app for criado lá.

Sobre o token de debug:
1. **Fixo no `env/dev.json`**, lido pelo `AppConfig`. Sobrevive a emulador apagado e app reinstalado.
2. **Gerado pelo SDK e copiado do logcat.** Nada sai do aparelho, mas cada emulador novo pede um cadastro novo, e o token aparece no logcat.

## Decisão
- **Dependência:** `firebase_app_check: ^0.5.2`.
- **Provedores:** Play Integrity em todo build release e o `AndroidDebugProvider` só fora do release. A escolha é uma função pura e testada.
- **Token de debug:** `APP_CHECK_DEBUG_TOKEN`, opcional, no `env/dev.json` (já fora do git). Só o `AppConfig` lê o valor.
  - No release, o `AppConfig.appCheckDebugToken` dobra para `''` na compilação (`kReleaseMode ? '' : String.fromEnvironment(...)`). Mesmo com o define num `env/prod.json` copiado do dev, o UUID não entra no `libapp.so`: conferido na sessão 034 com `strings` (0 ocorrências no release, 1 no profile de controle). O `chooseAttestation`, que recusa release com token na execução, fica como segunda barreira (achado M1 do `security-auditor` da 034).
  - APKs de debug e de profile levam o token dentro e usam o provedor de debug: nunca saem da máquina de desenvolvimento. Para testar fora dela, só o release.
  - O token não aparece em mensagem de erro, `toString` nem log. O redator de segredos mascara o token de debug quando ele vem com nome de campo (`debugToken`, `debug_token`, `APP_CHECK_DEBUG_TOKEN`), não um UUID solto; o token do App Check é JWT, já coberto.
  - Se vazar, o token é apagado no console (Security › App Check › Apps › Manage debug tokens) e outro é gerado.
- **Ativação:** logo depois do `Firebase.initializeApp` e antes de qualquer uso do Auth ou do Firestore. Uma falha no `activate` vai para o `report` e o app sobe mesmo assim, como no `bootstrapApp`. Descobrir, Buscar e Detalhes não dependem do Firebase.
- **Console, configuração "Play e APK direto":** `PLAY_RECOGNIZED` dispensado, `LICENSED` dispensado e `Device integrity` como mínimo. Entra o SHA-256 da chave de debug agora, e o da de release quando ela existir (Fase 4). A Firebase App Check API entra na restrição da chave (decisão 011).
- **Enforcement:** primeiro o app sai com o SDK e as métricas são acompanhadas. O enforcement no Firestore e no Auth só é ligado quando quase tudo estiver em "Verified". Como o do Auth está em Preview, ele é conferido no emulador (login com o token e recusa sem ele) antes de ser considerado feito.
- **TTL do token:** o padrão de 1 hora, que a política 2.1 cita. Mudar o TTL no console exige mudar a política junto.
- **Política 2.1:** com o App Check, o app fala com o Google (Play Integrity e App Check) sempre que usa o Auth ou o Firestore. A prova de rede da sessão 034 (release, sem conta: abertura, Estante, Perfil e Detalhes) só viu os hosts do TMDB, então a verificação fica ligada à conta e entra na política com a mesma base legal dela (execução de contrato). A política 2.1 é publicada no Pages antes de qualquer APK com App Check sair do desenvolvimento.
- Quando o app for para a Play, esta decisão é revista: o vínculo do projeto do Cloud no Play Console e a possibilidade de exigir o `PLAY_RECOGNIZED` se o APK direto deixar de existir.

## Consequências
- O `CLAUDE.md` ganha o `firebase_app_check` na stack. O `env/example.json` e o README ganham o campo `APP_CHECK_DEBUG_TOKEN`.
- O binário de release traz o código do provedor de debug, que vem do plugin. Sem o token, ele não serve para nada, e o Dart nunca o escolhe em release.
- A cota de 10 mil chamadas por dia do Play Integrity limita o número de aparelhos novos por dia (cada um atesta uma vez por hora no máximo, com renovação na metade do prazo). Para o público previsto, sobra. O alerta de uso do Firebase entra junto.
- Um cliente sem o SDK (versões antigas instaladas) perde o acesso quando o enforcement for ligado. Hoje não há versão publicada com login, então ninguém é afetado.
- O alerta de uso existe no Cloud Monitoring (sessão 034): política "Firestore perto da cota do Spark", com e-mail quando qualquer condição passar de 80% da cota diária, somada em janela móvel de 1 dia (`firestore_instance`, `ALIGN_SUM` + `REDUCE_SUM`, 86400 s): leituras acima de 40 mil, gravações acima de 16 mil, exclusões acima de 16 mil. A janela é móvel e a cota renova à meia-noite do Pacífico, então o alerta é aviso, não medida exata. O console mostra a condição grátis hoje, com preço anunciado para setembro de 2027: rever antes disso.
- O App Check não substitui as regras do Firestore. Uma conta legítima num aparelho íntegro ainda pode abusar da cota; os tetos das regras e do domínio continuam valendo (decisão 019).
- **O SDK nativo escreve o token de debug no logcat** (`DebugAppCheckProvider`, "This debug token is a secret") em todo build de debug e profile, mesmo com o token vindo do `env/dev.json` (sessão 034). Não é o nosso log e o redator não alcança. Por isso: logcat de debug não vai para issue, chat nem print; o release nunca usa o provedor de debug.
- Um token de debug por máquina e por pessoa, para revogar um sem afetar os outros. Token que aparecer num log compartilhado é revogado no console; logcat não vira artefato de CI. A lista de tokens cadastrados fica mínima e é revista no fim de cada sessão que a mexer.
- Hoje o SHA-256 cadastrado é o da chave de debug, que vira a âncora de qualquer APK assinado com ela. Quando a chave de release existir (Fase 4), o SHA-256 de debug sai do App Check e o desenvolvimento usa só tokens de debug.
- `Device integrity` é contornável com root e módulos que falsificam o veredito, e um token de 1 h pode ser extraído do app legítimo. O App Check reduz, mas não elimina, o abuso da cota do Spark: os tetos das regras e do domínio (decisão 019) e o alerta de uso continuam necessários.
- O enforcement do Auth está em Preview: o teste negativo (UUID não cadastrado, com `pm clear`, dá 403) é repetido a cada atualização do `firebase_app_check`.
- Os testes nunca usam o App Check real. O domínio e a composição usam fakes, e o `flutter test` não abre canal de plataforma.
