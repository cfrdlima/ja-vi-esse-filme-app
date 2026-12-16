# Sessão 040 — Fase 5: Estante das séries, dados

**Data**: 2026-12-15 · **Branch**: `feature/040-estante-das-series-dados` · **Status**: aberta

## Objetivo
Guardar as marcas, a nota e o dia das séries em `users/{uid}/series/{seriesId}`: regras, domínio, camada `data`, exclusão da conta e limpeza mensal. Sem UI: as telas e a montagem no `main.dart` ficam para a próxima sessão.

## Checklist

### Preparação
- [x] REFACTOR com os testes verdes: nomes neutros no que filmes e séries usam igual (`ShelfMovie` vira `ShelfTitle`, `MovieCopy` vira `TitleCopy`)

### Regras e exclusão da conta
- [x] RED/GREEN: só o dono lê e escreve `series`, com o id do TMDB
- [x] RED/GREEN: formato, datas do servidor, nota e dia como no filme; `lists` e documento sem marca recusados
- [x] RED/GREEN: `series` no `UserCollections.all`, e a exclusão da conta não deixa nada

### Dados
- [x] RED/GREEN: gateway e repositório na coleção escolhida, sem misturar filme e série com o mesmo id
- [x] RED/GREEN: `TmdbSeriesCopySource`, pelo `SeriesRepository.details`

### Limpeza mensal
- [x] RED/GREEN: cópia da série por `/tv/{id}` (`name`, com `original_name` de reserva)
- [x] RED/GREEN: série vencida renovada sem perder marcas, nota e dia; a que sumiu do TMDB é apagada
- [x] RED/GREEN: teto de escritas soma filmes e séries; relatório e `dev/LIMPEZA-MENSAL.md` atualizados

### Fechamento
- [x] `flutter analyze`, `flutter test` e testes das regras no emulador
- [x] `/revisar` (toca storage e regras: `security-auditor`)
- [x] Deploy das regras em 2026-12-15, com confirmação do usuário, **antes** de qualquer app desta branch usar o projeto real

### Achados do `/revisar` aceitos (sem bloqueantes)
- [x] RED/GREEN: 404 seguidos contados por coleção na limpeza mensal
- [x] RED/GREEN: cada chamada do gateway abre a coleção do `MediaKind` dele (antes, só o mapeamento do nome tinha teste)
- [x] Textos neutros nos erros, nos comentários e nos nomes dos testes das regras
- [x] `dev/ATENDIMENTO-EXCLUSAO.md` (fora do git) com `movies`, `series` e `lists`
- [x] Ordem do deploy, lista da política e pendências das telas no `PLANO.md`

## Decisões
Segue as decisões [013](../decisoes/013-documento-do-filme-no-firestore.md), [017](../decisoes/017-limpeza-mensal-com-admin-sdk.md), [018](../decisoes/018-nota-e-data-em-que-assistiu.md) e [026](../decisoes/026-series-separadas-dos-filmes.md). Nenhuma decisão nova.

## Commits

## Notas
- O repositório não mudou para as séries: cada instância do gateway fica presa à coleção do `MediaKind` dela.
- Os testes das regras do documento do filme rodam agora em `movies` e em `series` (`describeShelf`), com as mesmas asserções.
- A limpeza mensal recusa uma coleção sem endereço no TMDB, para nunca buscar um filme com o id de uma série.
- O emulador pede o JDK 21, e o `java` padrão da máquina é o 17: `JAVA_HOME=/usr/lib/jvm/java-21-openjdk` no comando.
- Para a próxima sessão: montar o `ShelfRepository` e o `TmdbSeriesCopySource` das séries, e fechar os streams das séries no logout (`closeUserDataStreams`).
- Regras publicadas com `firebase deploy --only firestore:rules --project ja-vi-esse-filme --account` da conta dona: a conta padrão da CLI dá 403, como na 017 e na 029.
