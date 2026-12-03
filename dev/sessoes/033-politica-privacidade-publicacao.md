# Sessão 033 — Fase 4: política de privacidade 2.0 pronta para publicar

**Data**: 2026-12-03 · **Branch**: `feature/033-politica-privacidade-publicacao` · **Status**: fechada

## Objetivo
Fechar a política de privacidade 2.0 para publicação (itens do PLANO: "Política de privacidade 2.0" e o da Fase 4): nenhum marcador `A REVISAR`, vigência com data real, permissões do manifest mesclado e números do cache de imagens conferidos, e a cópia publicada no Pages igual ao `docs/PRIVACIDADE.md`. Guardas automáticas em teste para a política não regredir.

## Checklist

### Pendências do usuário (destravam a publicação)
- [x] Primeira execução da limpeza mensal (`dev/LIMPEZA-MENSAL.md`, decisão 017). **Feita** em 2026-12-03: simulação e execução real zeradas, saída sem erro, credencial revogada no fim. A primeira tentativa falhou com `app/invalid-credential` porque o bloco colado inteiro rodou o `revoke` antes; nada foi gravado
- [x] Console: termos de tratamento de dados do Firebase. **Feito:** os Data Processing and Security Terms fazem parte dos Termos do Firebase, aceitos pela conta no console uma vez para todos os projetos (FAQ do Firebase); a aba Privacidade dos dados não tem mais um aceite separado, só a configuração dos Dados de Serviço
- [x] Console: S7. **Feito:** banco `(default)` em `southamerica-east1` com backups programados desativados (Google Cloud › Firestore); PITR e export exigem faturamento, e o projeto está no Spark (decisão 011). Nada entra na seção 7

### Guardas da política (TDD, `test/docs/privacy_policy_test.dart`)
- [x] RED/GREEN: a política não tem marcador `A REVISAR` (RED confirmado; verde depois dos 3 marcadores de publicação)
- [x] Guarda: a vigência tem data explícita (`a partir de D de mês de AAAA`); já verde, protege contra regressão
- [x] Guarda: a versão do `flutter_cache_manager` no `pubspec.lock` é a citada na política; já verde, quebra quando o pacote subir
- [x] REFACTOR: nada a limpar nos testes

### Texto
- [x] Marcadores do proxy (decisão 001) e do App Check (decisão 010): saíram da política para os itens do PLANO (combinado com o usuário)
- [x] Marcadores de publicação: termos do Firebase e S7 resolvidos com o resultado do console
- [x] Seção 12: incluir os relatórios de erro (Crashlytics, sessão 032) no que a 2.0 acrescenta
- [x] Conferir os 30 dias e as ~200 imagens no código do `flutter_cache_manager` 3.4.5. **Feito:** `Config` com `stalePeriod` 30 dias e `maxNrOfCacheObjects` 200; o excesso só sai se sem uso há mais de 1 dia; limpeza agendada 10 s depois de cada leitura do cache; o app usa o `DefaultCacheManager` sem config própria. O texto bate

### Verificação
- [x] Permissões do manifest mesclado do release iguais às da seção 9. **Feito** (`aapt2 dump permissions` do APK release): `INTERNET`, `ACCESS_NETWORK_STATE`, `USE_BIOMETRIC`, `USE_FINGERPRINT`, `READ_GSERVICES`; mais a `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` do androidx, interna e de nível signature
- [x] Prova de rede sem conta e com o switch do Crashlytics desligado. **Feito** no `Pixel_9` (API 36), APK release x86_64 instalado limpo, `adb emu network capture` por ~50 s (abertura, Descobrir, Detalhes, Estante, Perfil): DNS, SNI e SYNs (IPv4 e IPv6) só para `api.themoviedb.org` e `image.tmdb.org`; nenhum host do Google
- [x] Resumo do Sobre conferido no emulador (texto da 026 aparece; não cita os relatórios de erro, ver Notas)

### UI (pedido do usuário)
- [x] RED/GREEN: resumo do Sobre cita os relatórios de erro opt-in ("Os relatórios de erro só vão ao Google se você ligar no Perfil."); conferido no `Pixel_9` com o APK release

### Achados do `/revisar` (aceitos pelo usuário)
- [x] (1) Política: "Sem conta, […] não guarda dados seus fora do aparelho" contradiz o Crashlytics opt-in; corrigir e republicar. **Feito:** frase corrigida e republicada (`119ba13` no repositório de suporte, Pages conferido); a 2.0 manteve versão e vigência, por ser correção de texto no mesmo dia, sem dado novo
- [x] (2, 3) Guarda do cache: regex do lock ancorada, com `\r?\n` e `expect(isNotNull)`; versão com limite depois do número
- [x] (4) Log: termo de tratamento de dados do Auth e do Firestore. **Feito:** os Data Processing and Security Terms do Firebase cobrem o Crashlytics; o Auth e o Firestore seguem os Termos do Google Cloud com o Cloud Data Processing Addendum. O projeto não é Starter Tier: esse tipo é provisionado pelo Google a partir de um produto compatível (como o AI Studio) e não pode ser criado à mão (docs.cloud.google.com/docs/starter-tier), e o `ja-vi-esse-filme` foi criado pelo usuário no console do Firebase. O console não mostra um rótulo de tier. A frase da política (Google como operador) se sustenta; na próxima versão, citar "os termos de tratamento de dados do Firebase e do Google Cloud"
- [x] (5) Guarda: `firebase_app_check` no `pubspec.yaml` ou host além do TMDB no `AppConfig.allowedHosts` exige a política citar o App Check ou o proxy
- [x] (6, 7) Guarda da vigência presa à linha do cabeçalho; nome da guarda do cache diz que só confere a versão citada
- [x] (8) Comentários internos da política: "marcador `A REVISAR`" e 2.0 publicada
- [x] (9) PLANO: texto do item da 2.0 no passado; item da Fase 4 separa o automatizado do conferido à mão
- [x] (10) ARB: "se você ligar o envio no Perfil"
- [x] (11–13) BACKLOG: prova de rede longa, itens já feitos, linha 126 e a linha `Claude-Session` em commits públicos

### Publicação (ação pública, confirmar antes)
- [x] Vigência com a data real da publicação: 3 de dezembro de 2026
- [x] Cópia no `ja-vi-esse-filme-suporte` pelo procedimento da decisão 006, com o ok do usuário: clone novo, comentários tirados, gitleaks 8.30.1 (checksum do CI) sem vazamento nos dois repositórios, commit `6919069` com o e-mail noreply; Pages gerado e conferido no ar (2.0, vigência certa, sem comentário interno). README e `_config.yml` com o nome novo
- [x] Republicar a página de exclusão (nome novo da 031, frase da limpeza mensal, identificador da conta Google, listas, notas e dias), no mesmo commit
- [x] Marcar no PLANO os itens da 2.0 e da Fase 4

## Decisões
Nenhuma nova. Seguidas: [006](../decisoes/006-politica-de-privacidade-publica.md) (procedimento de publicação), [011](../decisoes/011-arquivos-firebase-versionados-e-spark.md) (Spark, sem PITR nem export), [017](../decisoes/017-limpeza-mensal-com-admin-sdk.md) (primeira execução da limpeza) e [022](../decisoes/022-crash-reporting-com-crashlytics.md) (Crashlytics na 2.0).

## Commits
- 58aee8b docs: termos de tratamento de dados do Auth e do Firestore registrados
- 100abed docs: política corrigida republicada no Pages
- 29bbfcb docs: achados do /revisar da 033 no PLANO, no BACKLOG e no log
- be3554d fix: política sem a contradição entre o uso sem conta e os relatórios de erro
- 2995ba5 add: resumo do Sobre diz que o envio é ligado no Perfil
- 3650093 test: resumo do Sobre diz o que é ligado no Perfil
- d93cc81 test: guardas da política ancoradas e App Check ou proxy exigem a política citá-los
- dd6d85d add: resumo do Sobre cita os relatórios de erro opt-in
- f93a82a test: resumo do Sobre cita os relatórios de erro opt-in
- 173200a docs: política 2.0 publicada no Pages
- 64a46cb docs: vigência da política 2.0 em 3 de dezembro de 2026, sem marcadores
- 6aa1d82 docs: marcadores dos termos do Firebase e do backup do Firestore resolvidos
- 89518fe docs: primeira execução da limpeza mensal registrada
- 72d0e0d docs: verificação do manifest, do cache e da rede sem conta na sessão 033
- e0b63f0 docs: pendências do proxy e do App Check saem da política para o PLANO; 2.0 cita os relatórios de erro
- 5313d21 test: guardas da política de privacidade (marcadores, vigência e versão do cache)
- (este) docs: fecha sessão 033

Repositório de suporte: `6919069` (política 2.0, página de exclusão e nome novo) e `119ba13` (correção da frase do uso sem conta).

## Notas
- Verificação final: `format`, `analyze --fatal-infos`, 2113 testes, `l10n` sem mudança, `pub get --enforce-lockfile`, gitleaks 8.30.1 e 290 testes do `firestore/` (regras e limpeza), tudo verde e local (CI travado).
- Pendente: prova de rede mais longa, linha `Claude-Session` nos commits públicos e citar os termos do Google Cloud na próxima versão da política (BACKLOG).
- O `security-auditor` não tinha o gitleaks no PATH; ele ficou no scratchpad, conferido pelo checksum do CI.
- `firestore/`: a limpeza rodou com `npm ci --omit=dev`; antes do `npm test` das regras, rodar o `npm ci --ignore-scripts` completo.
- Resumo do Sobre: não citava os relatórios de erro opt-in (sessão 032); frase incluída no ARB a pedido do usuário.
- Emulador `Pixel_9` com 95% do `/data` cheio: o APK universal (62 MB) não instala; usar `--split-per-abi --target-platform android-x64`.
- Não há `env/prod.json` na máquina; o build release da verificação usou o `env/dev.json` (as permissões não dependem dele).
