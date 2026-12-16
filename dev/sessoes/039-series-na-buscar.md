# Sessão 039 — Fase 5: séries na Buscar

**Data**: 2026-12-15 · **Branch**: `feature/039-series-na-buscar` · **Status**: aberta

## Objetivo
Buscar séries na aba Buscar, com o mesmo seletor "Filmes | Séries" do Descobrir. O campo é um só: trocar o seletor busca o termo digitado do outro lado. O toque no resultado abre os Detalhes da série dentro da aba.

## Checklist

### Preparação
- [ ] Consulta à `ui-ux-pro-max` (stack Flutter) e seção do seletor no override `buscar.md`
- [ ] Conferir na documentação do TMDB os parâmetros e os campos do `/search/tv`
- [ ] REFACTOR antes do segundo uso, com os testes verdes: `SearchQuery` vai para `core/`, e a tela e o estado da Buscar vão para `features/search`, que junta filmes e séries como a `features/discover`

### Domínio e dados
- [ ] RED/GREEN: busca no datasource (`search/tv`, `include_adult=false`, página), com as fixtures `search_tv_page1.json` e `search_tv_empty.json`
- [ ] RED/GREEN: `SeriesRepository.search`, que recusa página menor que 1

### Estado
- [ ] RED/GREEN: `SearchNotifier` começa em Filmes, e a troca para Séries busca na hora o termo que está no campo
- [ ] RED/GREEN: a troca sem termo válido não pede nada, e a troca durante o debounce faz um pedido só, do lado escolhido
- [ ] RED/GREEN: a resposta atrasada do lado anterior é descartada
- [ ] RED/GREEN: a troca não fura a espera do 429, e a busca sai no lado escolhido quando a espera acaba

### Tela
- [ ] RED/GREEN: seletor acima do campo, com o texto e o foco do campo preservados na troca
- [ ] RED/GREEN: rótulo do campo, vazio e anúncio de carregamento próprios das séries
- [ ] RED/GREEN: os 4 estados em Séries, acessíveis em 320dp com fonte normal e 2x, também com o teclado aberto
- [ ] RED/GREEN: rota `/buscar/serie/:id`; o toque no pôster abre os detalhes, e o voltar devolve os resultados em Séries na mesma rolagem

### Fechamento
- [ ] Verificação no emulador (TMDB real): busca, vazio, erro sem rede, troca do seletor com termo, fonte 2x com teclado
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
