# Sessão 038 — Fase 5: app na vertical e Detalhes da série

**Data**: 2026-12-15 · **Branch**: `feature/038-detalhes-da-serie` · **Status**: aberta

## Objetivo
Travar o app na vertical e abrir os Detalhes da série pelo toque no pôster do Descobrir, com sinopse, gêneros, número de temporadas, nota, elenco e trailers. Sem marcas: a Estante das séries é outra sessão.

## Checklist

### App na vertical
- [ ] RED: teste do manifest exige `android:screenOrientation="portrait"` na `MainActivity`
- [ ] GREEN: atributo no `AndroidManifest.xml`

### Preparação
- [ ] Consulta à `ui-ux-pro-max` (stack Flutter) e seção da série no override `detalhes.md`
- [ ] REFACTOR antes do segundo uso, com os testes verdes: `CastMember`, `Trailer` (com a ordem e o teto), o parse de elenco, vídeos e sinopse original, e os widgets comuns dos detalhes (cabeçalho, gêneros, sinopse, elenco, trailers, skeleton, `PosterHero`) vão da feature de filmes para `core/`

### Domínio e dados
- [ ] RED/GREEN: `SeriesDetails`, com os tetos de elenco e trailers
- [ ] RED/GREEN: `SeriesDetailsModel`, com fixtures completa, sem sinopse em pt-BR e degradada; elenco do `aggregate_credits` (`roles[]`)
- [ ] RED/GREEN: datasource (`tv/{id}`, `append_to_response=aggregate_credits,translations,videos`) e `SeriesRepository.details`

### Tela
- [ ] RED/GREEN: `SeriesDetailsNotifier` (carregando, não encontrado, erro, sucesso)
- [ ] RED/GREEN: `SeriesDetailsScreen` com os 4 estados, acessível em 320dp com fonte normal e 2x
- [ ] RED/GREEN: rota `/descobrir/serie/:id`, com id inválido em "não encontrada"
- [ ] RED/GREEN: toque no `SeriesPoster` abre os detalhes, o pôster voa, e o voltar devolve a grade em Séries na mesma rolagem

### Fechamento
- [ ] Verificação no emulador (TMDB real): os estados, a fonte 2x, um trailer e o celular deitado
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
