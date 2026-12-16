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
- [x] Emulador, com a API real
- [x] `/revisar` (toca rede: `security-auditor`): nenhum bloqueante

### Achados do emulador e do `/revisar` aceitos
- [x] RED/GREEN: "Episódio 1", e não "1. Episódio 1"
- [x] RED/GREEN: skeleton rolável em tela baixa
- [x] RED/GREEN: sinopse aberta continua aberta ao rolar
- [x] Testes da temporada 0 e do `SeasonNotifier`
- [x] Política de privacidade: as temporadas, no item do `PLANO.md`

## Decisões

## Commits

## Notas
