# Sessão 064 — Acabamento de UX: trailer, transição entre estados e vão do elenco

**Data**: 2026-12-17 · **Branch**: `feature/064-acabamento-ux` · **Status**: aberta

## Objetivo
Fechar três pendências de interface do backlog: um toque duplo no trailer abre o YouTube duas vezes, a troca entre carregando, erro e sucesso é instantânea (o `MASTER.md` §7 pede transição sutil), e há um vão grande entre a fileira do elenco e o título "Trailers" nos Detalhes.

## Checklist
- [ ] **Toque duplo no link externo** (`ExternalLinkTile`, que serve trailers e a tela "Sobre")
  - [ ] RED: dois toques seguidos chamam o `ExternalLinkOpener` uma vez só
  - [ ] RED: depois que o `open` termina (sucesso ou `LinkNotOpened`), o toque volta a abrir
  - [ ] GREEN: trava o tile enquanto o `open` está em andamento, com checagem de `mounted`
  - [ ] REFACTOR
- [ ] **Transição entre estados** (widget comum em `core/widgets/`)
  - [ ] Consultar a `ui-ux-pro-max` (stack Flutter e `ux`, movimento e estado)
  - [ ] RED: a troca de estado mostra o filho antigo e o novo durante a transição (fade + deslocamento ≤ 12dp, `AppMotion.medium`, `easeOutCubic`)
  - [ ] RED: com `disableAnimations`, a troca é imediata
  - [ ] GREEN: widget de transição
  - [ ] RED/GREEN: aplicar no `DetailsScaffold` (filmes e séries) sem quebrar o Hero do pôster
  - [ ] RED/GREEN: aplicar nas grades paginadas (`PagedGridView`, `ShelfTitlesView`) e na Buscar, onde a troca é do corpo inteiro
  - [ ] REFACTOR e registro no `MASTER.md` §7
- [ ] **Vão entre o elenco e "Trailers"**
  - [ ] Reproduzir no emulador e medir a causa (altura do cartão mais alto da fileira, padding do `ListTile` ou outra)
  - [ ] RED: teste da distância entre a fileira e o título seguinte
  - [ ] GREEN e REFACTOR
- [ ] Piso de acessibilidade (decisão 020) nos widgets tocados
- [ ] Tríade: `flutter analyze`, `flutter test` e emulador (Detalhes de filme e de série, Descobrir, Buscar, "Sobre")
- [ ] Item do backlog de cada pendência resolvida removido

## Decisões

## Commits

## Notas
