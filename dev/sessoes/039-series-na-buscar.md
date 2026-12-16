# Sessão 039 — Fase 5: séries na Buscar

**Data**: 2026-12-15 · **Branch**: `feature/039-series-na-buscar` · **Status**: fechada

## Objetivo
Buscar séries na aba Buscar, com o mesmo seletor "Filmes | Séries" do Descobrir. O campo é um só: trocar o seletor busca o termo digitado do outro lado. O toque no resultado abre os Detalhes da série dentro da aba.

## Checklist

### Preparação
- [x] Consulta à `ui-ux-pro-max` (stack Flutter) e seção do seletor no override `buscar.md`
- [x] Conferir na documentação do TMDB os parâmetros e os campos do `/search/tv`
- [x] REFACTOR antes do segundo uso, com os testes verdes: `SearchQuery` vai para `core/`, e a tela e o estado da Buscar vão para `features/search`, que junta filmes e séries como a `features/discover`

### Domínio e dados
- [x] RED/GREEN: busca no datasource (`search/tv`, `include_adult=false`, página), com as fixtures `search_tv_page1.json` e `search_tv_empty.json`
- [x] RED/GREEN: `SeriesRepository.search`, que recusa página menor que 1

### Estado
- [x] RED/GREEN: `SearchNotifier` começa em Filmes, e a troca para Séries busca na hora o termo que está no campo
- [x] RED/GREEN: a troca sem termo válido não pede nada, e a troca durante o debounce faz um pedido só, do lado escolhido
- [x] RED/GREEN: a resposta atrasada do lado anterior é descartada
- [x] RED/GREEN: a troca não fura a espera do 429, e a busca sai no lado escolhido quando a espera acaba

### Tela
- [x] RED/GREEN: seletor acima do campo, com o texto e o foco do campo preservados na troca
- [x] RED/GREEN: rótulo do campo, vazio e anúncio de carregamento próprios das séries
- [x] RED/GREEN: os 4 estados em Séries, acessíveis em 320dp com fonte normal e 2x, também com o teclado aberto
- [x] RED/GREEN: rota `/buscar/serie/:id`; o toque no pôster abre os detalhes, e o voltar devolve os resultados em Séries na mesma rolagem

### Fechamento
- [x] Verificação no emulador (TMDB real): busca, vazio, erro sem rede, troca do seletor com termo, fonte 2x com teclado
- [x] `/revisar` (toca rede: `security-auditor`)

### Achados do `/revisar` aceitos (sem bloqueantes)
- [x] RED/GREEN: apagar e redigitar durante a espera do 429 mostra o aviso, e não a tela inicial
- [x] Teste da página seguinte da busca, de filmes e de séries, conferido por mutação
- [x] REFACTOR: cabeçalho e corpo da `SearchScreen` fora do `LayoutBuilder`; `MediaKind` em `core/media/`
- [x] `buscar.md`, comentários, descrições do ARB e o item da política de privacidade no `PLANO.md`

## Decisões
Segue as decisões [026](../decisoes/026-series-separadas-dos-filmes.md) e [020](../decisoes/020-piso-de-acessibilidade-nos-testes.md). Aprovado na abertura: a troca do seletor descarta os resultados do outro lado, e voltar busca de novo.

## Commits
- `96154a2` docs: abre sessão 039
- `4ff33b0` refactor: busca em feature própria e termo de busca em core
- `b48ebfd` add: busca de séries no domínio e nos dados
- `4dd35e3` add: estado da Buscar com troca entre filmes e séries
- `031fce6` add: séries na tela Buscar com o seletor Filmes e Séries
- `61b5e0d` fix: rótulo do campo de busca não encosta no seletor com a fonte 2x
- `743d67d` fix: busca na espera do limite do TMDB avisa na tela, e achados do /revisar
- `586e5e0` docs: log da sessão 039 e achados do /revisar

## Notas
- Verificado no emulador (`Pixel_9_Pro`, debug, TMDB real): busca, troca do seletor com termo, detalhes e volta, vazio, erro sem rede, e fonte 2x em 320dp. Foi ali que apareceu o rótulo do campo encostado no seletor, corrigido com teste.
- Só por teste automático: o teclado encaixado na tela (o emulador mostrou só a barra flutuante) e a espera do 429. As correções do `/revisar` vieram depois da verificação no emulador.
- Pendente: a política de privacidade com as séries, antes de qualquer APK com séries (Fase 7).
- No BACKLOG: o 429 de uma lista já descartada se perde.
