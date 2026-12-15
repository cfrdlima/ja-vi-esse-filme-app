# Sessão 037 — Fase 5: séries no Descobrir

**Data**: 2026-12-15 · **Branch**: `feature/037-series-no-descobrir` · **Status**: fechada (2026-12-15)

## Objetivo
Pôr o seletor "Filmes | Séries" no topo do Descobrir (decisão 026), com as séries Em alta, No ar e Mais bem avaliadas em grade com paginação infinita. Nos filmes, "Em alta" entra no lugar de "Populares", e "Em breve" é novo (decisão 027).

## Checklist
- [x] Override `descobrir.md`: seletor e categorias novas, com a consulta à `ui-ux-pro-max`
- [x] REFACTOR antes do segundo uso, com os testes verdes: a paginação (`PagedNotifier`, `PagedState`), a grade, o pôster e o `TmdbJson` vão da feature de filmes para `core/`
- [x] RED/GREEN: categorias dos filmes (`trending/movie/week`, `movie/upcoming` com `region=BR`)
- [x] RED/GREEN: `Series`, `SeriesCategory`, model com parse defensivo, datasource e repositório
- [x] RED/GREEN: estado das séries no Descobrir, que só pede ao TMDB quando a pessoa abre Séries
- [x] RED/GREEN: `MediaKindSelector`, com alvo ≥ 48dp, semântica de selecionado e fonte 2x em 320dp
- [x] RED/GREEN: Descobrir com os 4 estados das séries, e a volta a Filmes no ponto em que estava
- [x] Montagem no `main.dart` e no router
- [x] Verificação no emulador (`Pixel_9_Pro`, debug, TMDB real): filmes Em alta e Em breve, séries Em alta e No ar, e o seletor com a fonte 2x
- [x] `/revisar` (toca rede: `security-auditor`). Sem bloqueante, crítico, alto nem médio
  - [x] Pouca altura (celular deitado, fonte grande) espremia a grade: o seletor e os chips rolam junto com ela (RED/GREEN, `DiscoverLayout`), conferido no emulador
  - [x] Rolagem das séries com teste, separada da dos filmes
  - [x] Item com `adult: true` descartado no `parseTmdbPage`, para filmes, séries e busca (RED/GREEN)
  - [x] Testes do `SeriesPoster` e do `parseTmdbPage`; textos e comentários desatualizados
  - Política com as séries antes de qualquer APK com séries: no PLANO (Fase 7). Testes próprios do código genérico de `core/`: no BACKLOG

## Decisões
Segue as decisões [026](../decisoes/026-series-separadas-dos-filmes.md) e [027](../decisoes/027-recursos-do-tmdb.md).

## Commits
- 006c630 docs: abre sessão 037
- 7d399be refactor: paginação, grade e pôster compartilhados em core
- fb25e9f add: filmes Em alta e Em breve no Descobrir
- 9b8b779 add: domínio e dados das séries do TMDB
- a391a31 add: séries no Descobrir com o seletor Filmes e Séries
- 444ea4a docs: log da sessão 037 com a verificação no emulador
- 37a015a fix: descarta item adulto das listas do TMDB
- 6b85798 fix: seletor do Descobrir rola com a grade quando falta altura

## Notas
- O toque numa série ainda não abre nada: os Detalhes da série são a próxima sessão.
- "Mais bem avaliados" virou "Melhores": com quatro categorias, o rótulo antigo quebrava a linha dos chips num celular de 412dp.
- O `domain_purity_test.dart` passou a aceitar o `core/paging/paged_result.dart` no domínio, e confere que os arquivos de `core/` aceitos também são Dart puro.
- O `DiscoverScreen` foi para `lib/features/discover`, porque junta as features de filmes e de séries.
- Fechamento, equivalente local do CI (Actions travado): format sem mudança, `flutter analyze --fatal-infos` limpo, 2205 testes verdes e gitleaks sem vazamento. Os testes das regras do Firestore não rodaram, porque nada mudou nelas.
