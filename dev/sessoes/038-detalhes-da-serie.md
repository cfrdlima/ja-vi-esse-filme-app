# Sessão 038 — Fase 5: app na vertical e Detalhes da série

**Data**: 2026-12-15 · **Branch**: `feature/038-detalhes-da-serie` · **Status**: fechada

## Objetivo
Travar o app na vertical e abrir os Detalhes da série pelo toque no pôster do Descobrir, com sinopse, gêneros, número de temporadas, nota, elenco e trailers. Sem marcas: a Estante das séries é outra sessão.

## Checklist

### App na vertical
- [x] RED: teste do manifest exige `android:screenOrientation="portrait"` na `MainActivity`
- [x] GREEN: atributo no `AndroidManifest.xml`

### Preparação
- [x] Consulta à `ui-ux-pro-max` (stack Flutter) e seção da série no override `detalhes.md`
- [x] REFACTOR antes do segundo uso, com os testes verdes: `CastMember`, `Trailer` (com a ordem e o teto), o parse de elenco, vídeos e sinopse original, e os widgets comuns dos detalhes (cabeçalho, gêneros, sinopse, elenco, trailers, skeleton, `PosterHero`) vão da feature de filmes para `core/`

### Domínio e dados
- [x] RED/GREEN: `SeriesDetails`, com os tetos de elenco e trailers
- [x] RED/GREEN: `SeriesDetailsModel`, com fixtures completa, sem sinopse em pt-BR e degradada; elenco do `aggregate_credits` (`roles[]`)
- [x] RED/GREEN: datasource (`tv/{id}`, `append_to_response=aggregate_credits,translations,videos`) e `SeriesRepository.details`

### Tela
- [x] RED/GREEN: `SeriesDetailsNotifier` (carregando, não encontrado, erro, sucesso)
- [x] RED/GREEN: `SeriesDetailsScreen` com os 4 estados, acessível em 320dp com fonte normal e 2x
- [x] RED/GREEN: rota `/descobrir/serie/:id`, com id inválido em "não encontrada"
- [x] RED/GREEN: toque no `SeriesPoster` abre os detalhes, o pôster voa, e o voltar devolve a grade em Séries na mesma rolagem

### Fechamento
- [x] Verificação no emulador (`Pixel_9_Pro`, debug, TMDB real): sucesso, erro sem rede, fonte 2x, trailer no YouTube, volta à grade na mesma rolagem e tela em pé com o celular deitado
- [x] `/revisar` (toca rede: `security-auditor`): sem bloqueantes e sem achados de segurança

### Achados do `/revisar` aceitos
- [x] RED/GREEN: gêneros de série que o TMDB manda em inglês aparecem em português
- [x] Teste de caracterização, conferido por mutação: o pôster da série segue voando quando os detalhes chegam no meio do voo
- [x] REFACTOR: apagar os typedefs de estado dos detalhes, usados só por testes
- [x] REFACTOR: chaves comuns do ARB com nome neutro
- [x] Comentários e item da política de privacidade no `PLANO.md`

## Decisões
Segue as decisões [026](../decisoes/026-series-separadas-dos-filmes.md), [027](../decisoes/027-recursos-do-tmdb.md), [008](../decisoes/008-sinopse-original-via-translations.md) (sinopse original) e [020](../decisoes/020-piso-de-acessibilidade-nos-testes.md) (acessibilidade).

## Commits
- `afdf06a` docs: abre sessão 038
- `5ffdd5d` add: app só na vertical
- `452393a` refactor: partes comuns dos detalhes em core
- `a69b055` add: detalhes da série no domínio e nos dados
- `46c94a1` add: tela de detalhes da série aberta pelo Descobrir
- `50204c2` docs: log da sessão 038 com a verificação no emulador
- `fb6e5e0` add: gêneros de série em português quando o TMDB manda em inglês
- `ceebcba` refactor: textos comuns dos detalhes com nome neutro e sem typedefs de estado
- `e2bbdd0` test: voo do pôster da série quando os detalhes chegam no meio
- `513598d` docs: achados do /revisar da sessão 038

## Notas
- O `/tv/{id}` aceita `aggregate_credits`, `translations` e `videos` no `append_to_response`: conferido no emulador, porque a documentação não lista os itens.
- O TMDB manda alguns gêneros de série em inglês mesmo com `language=pt-BR` ("Action & Adventure", "Sci-Fi & Fantasy"). O `SeriesDetailsModel` traduz pelo nome; um nome desconhecido aparece como veio.
- A partir do Android 16, conforme o `targetSdk`, o sistema ignora a trava vertical em telas de 600dp ou mais (tablet). Por isso o `DiscoverLayout` continua tratando pouca altura. O `Info.plist` do iOS não mudou: o app é só Android por enquanto.
- Pendente: os gêneros traduzidos só foram conferidos por teste, depois da verificação no emulador. Seis dos oito nomes em inglês não foram vistos numa resposta real do TMDB.
- Pendente: a política de privacidade com as séries, antes de qualquer APK com séries (Fase 7).
