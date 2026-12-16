# Sessão 047 — Fase 6: Temporadas e episódios

**Data**: 2026-12-16 · **Branch**: `feature/047-temporadas` · **Status**: fechada em 2026-12-16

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
Segue as decisões [001](../decisoes/001-chave-tmdb-e-sessao.md), [026](../decisoes/026-series-separadas-dos-filmes.md) e [027](../decisoes/027-recursos-do-tmdb.md). A temporada abre uma tela própria, e não uma lista expansível. A sinopse de episódio sem tradução some (override `temporada.md`). Nenhuma decisão nova.

## Commits
- `d3ee3e6` refactor: texto recolhido, duração e título de seção no core
- `79425fe` add: temporadas e episódios da série
- `5632a4a` fix: número do episódio repetido no nome genérico
- `dd85735` fix: achados do /revisar da 047

## Notas
- **Emulador (16/12, sem conta, API real, Api34_Phone):** Eşref Tek mostra "Temporada 1, 8 episódios", e a temporada lista os oito, com data e duração; fonte 2x sem corte; o voltar devolve a série.
- **Não conferido no emulador:** série com muitas temporadas e especiais, episódio com sinopse, TalkBack e as outras três origens (cobertas por teste).
- **`/revisar`:** achados aceitos sem perguntar, como na 045.
- **Fechamento:** lockfile, l10n, format, analyze, 2646 testes do Flutter, 414 das regras e da limpeza no emulador e gitleaks conferidos localmente, porque o GitHub Actions continua travado.
