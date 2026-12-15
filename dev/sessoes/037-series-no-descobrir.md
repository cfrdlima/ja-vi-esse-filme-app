# Sessão 037 — Fase 5: séries no Descobrir

**Data**: 2026-12-15 · **Branch**: `feature/037-series-no-descobrir` · **Status**: aberta

## Objetivo
Pôr o seletor "Filmes | Séries" no topo do Descobrir (decisão 026), com as séries Em alta, No ar e Mais bem avaliadas em grade com paginação infinita. Nos filmes, "Em alta" entra no lugar de "Populares", e "Em breve" é novo (decisão 027).

## Checklist
- [ ] Override `descobrir.md`: seletor e categorias novas, com a consulta à `ui-ux-pro-max`
- [ ] REFACTOR antes do segundo uso, com os testes verdes: a paginação (`PagedNotifier`, `PagedState`), a grade, o pôster e o `TmdbJson` vão da feature de filmes para `core/`
- [ ] RED/GREEN: categorias dos filmes (`trending/movie/week`, `movie/upcoming` com `region=BR`)
- [ ] RED/GREEN: `Series`, `SeriesCategory`, model com parse defensivo, datasource e repositório
- [ ] RED/GREEN: estado das séries no Descobrir, que só pede ao TMDB quando a pessoa abre Séries
- [ ] RED/GREEN: `MediaKindSelector`, com alvo ≥ 48dp, semântica de selecionado e fonte 2x em 320dp
- [ ] RED/GREEN: Descobrir com os 4 estados das séries, e a volta a Filmes no ponto em que estava
- [ ] Montagem no `main.dart` e no router
- [ ] Verificação no emulador
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões
Segue as decisões [026](../decisoes/026-series-separadas-dos-filmes.md) e [027](../decisoes/027-recursos-do-tmdb.md).

## Commits

## Notas
- O toque numa série ainda não abre nada: os Detalhes da série são a próxima sessão.
