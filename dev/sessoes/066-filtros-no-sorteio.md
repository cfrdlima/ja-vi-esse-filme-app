# Sessão 066 — Os filtros da Buscar no sorteio

**Data**: 2026-12-21 · **Branch**: `feature/066-filtros-no-sorteio` · **Status**: aberta

## Objetivo
O sorteio ("O que ver hoje?") só filtra por streamings, gênero e, nos filmes, duração. Passa a ter todos os filtros da Buscar, com a mesma barra.

## Checklist
- [ ] **Barra de filtros da Buscar no sorteio** (`TitleFiltersBar`)
  - [ ] RED: streamings, gênero, país e nota à vista; o resto em "Mais filtros"; estúdio, duração e idade só em filmes, emissora só em séries
  - [ ] RED: a nota começa em "7 ou mais" e pode ser trocada ou tirada
  - [ ] GREEN
  - [ ] REFACTOR: `kind` no lugar de `withRuntime`
- [ ] Guarda: "Limpar filtros" volta para a nota 7
- [ ] Acessibilidade: "Mais filtros" aberto com fonte 2x em 320dp
- [ ] Override `sortear.md` e fluxo do Maestro
- [ ] Tríade: `flutter analyze`, `flutter test` e emulador
- [ ] `/revisar`

## Decisões

## Commits

## Notas
