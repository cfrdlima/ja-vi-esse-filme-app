# Sessão 040 — Fase 5: Estante das séries, dados

**Data**: 2026-12-15 · **Branch**: `feature/040-estante-das-series-dados` · **Status**: aberta

## Objetivo
Guardar as marcas, a nota e o dia das séries em `users/{uid}/series/{seriesId}`: regras, domínio, camada `data`, exclusão da conta e limpeza mensal. Sem UI: as telas e a montagem no `main.dart` ficam para a próxima sessão.

## Checklist

### Preparação
- [ ] REFACTOR com os testes verdes: nomes neutros no que filmes e séries usam igual (`ShelfMovie` vira `ShelfTitle`, `MovieCopy` vira `TitleCopy`)

### Regras e exclusão da conta
- [ ] RED/GREEN: só o dono lê e escreve `series`, com o id do TMDB
- [ ] RED/GREEN: formato, datas do servidor, nota e dia como no filme; `lists` e documento sem marca recusados
- [ ] RED/GREEN: `series` no `UserCollections.all`, e a exclusão da conta não deixa nada

### Dados
- [ ] RED/GREEN: gateway e repositório na coleção escolhida, sem misturar filme e série com o mesmo id
- [ ] RED/GREEN: `TmdbSeriesCopySource`, pelo `SeriesRepository.details`

### Limpeza mensal
- [ ] RED/GREEN: cópia da série por `/tv/{id}` (`name`, com `original_name` de reserva)
- [ ] RED/GREEN: série vencida renovada sem perder marcas, nota e dia; a que sumiu do TMDB é apagada
- [ ] RED/GREEN: travas e teto de escritas somam filmes e séries; relatório e `dev/LIMPEZA-MENSAL.md` atualizados

### Fechamento
- [ ] `flutter analyze`, `flutter test` e testes das regras no emulador
- [ ] `/revisar` (toca storage e regras: `security-auditor`)
- [ ] Deploy das regras, só com confirmação do usuário

## Decisões

## Commits

## Notas
