# Sessão 047 — Fase 6: Temporadas e episódios

**Data**: 2026-12-16 · **Branch**: `feature/047-temporadas` · **Status**: aberta

## Objetivo
Mostrar nos Detalhes da série uma fileira com as temporadas. Tocar numa delas abre a lista dos episódios, só para leitura.

## Checklist

### Domínio e dados
- [x] RED/GREEN: temporadas na ordem, com os especiais no fim e sem as vazias
- [x] RED/GREEN: `seasons` nos detalhes, com parse defensivo
- [x] RED/GREEN: `/tv/{id}/season/{n}` no repositório

### Tela
- [x] Overrides `detalhes.md` e `temporada.md` (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: fileira das temporadas nos Detalhes
- [x] RED/GREEN: tela da temporada com os 4 estados, leitor de tela e fonte 2x
- [x] RED/GREEN: rota nas quatro origens, e o voltar
- [x] REFACTOR: `ExpandableText`, `formatRuntime` e o título de seção no `core`

### Fechamento
- [x] `flutter analyze` e `flutter test`
- [ ] Emulador, com a API real
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
