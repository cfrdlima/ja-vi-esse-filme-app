# Sessão 038 — Fase 5: app na vertical e Detalhes da série

**Data**: 2026-12-15 · **Branch**: `feature/038-detalhes-da-serie` · **Status**: aberta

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
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
- O `/tv/{id}` aceita `aggregate_credits`, `translations` e `videos` no `append_to_response`: conferido no emulador, porque a documentação não lista os itens.
- O TMDB manda alguns gêneros de série em inglês mesmo com `language=pt-BR` ("Action & Adventure", "Sci-Fi & Fantasy").
- A partir do Android 16, conforme o `targetSdk`, o sistema ignora a trava vertical em telas de 600dp ou mais (tablet). Por isso o `DiscoverLayout` continua tratando pouca altura. O `Info.plist` do iOS não mudou: o app é só Android por enquanto.
