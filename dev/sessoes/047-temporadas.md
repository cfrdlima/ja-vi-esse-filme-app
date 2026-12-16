# Sessão 047 — Fase 6: Temporadas e episódios

**Data**: 2026-12-16 · **Branch**: `feature/047-temporadas` · **Status**: aberta

## Objetivo
Mostrar nos Detalhes da série uma fileira com as temporadas. Tocar numa delas abre a lista dos episódios, só para leitura.

## Checklist

### Domínio e dados
- [ ] RED/GREEN: temporadas na ordem, com os especiais no fim e sem as vazias
- [ ] RED/GREEN: `seasons` nos detalhes, com parse defensivo
- [ ] RED/GREEN: `/tv/{id}/season/{n}` no repositório

### Tela
- [ ] Overrides `detalhes.md` e `temporada.md` (consulta à `ui-ux-pro-max`)
- [ ] RED/GREEN: fileira das temporadas nos Detalhes
- [ ] RED/GREEN: tela da temporada com os 4 estados, leitor de tela e fonte 2x
- [ ] RED/GREEN: rota nas quatro origens, e o voltar
- [ ] REFACTOR: `ExpandableText`, `formatRuntime` e o título de seção no `core`

### Fechamento
- [ ] `flutter analyze` e `flutter test`
- [ ] Emulador, com a API real
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
