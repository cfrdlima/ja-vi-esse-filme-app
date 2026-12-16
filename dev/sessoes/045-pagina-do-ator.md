# Sessão 045 — Fase 6: Página do ator

**Data**: 2026-12-16 · **Branch**: `feature/045-pagina-do-ator` · **Status**: fechada em 2026-12-16

## Objetivo
Tocar numa pessoa do elenco abre a página dela, com foto, biografia e os filmes e séries em que atuou. Tocar num título abre os Detalhes dele, e o voltar devolve passo a passo.

## Checklist

### Domínio e dados
- [x] RED/GREEN: regra dos títulos da pessoa (mais conhecidos primeiro, sem repetidos, teto de 30, participações só de reserva)
- [x] RED/GREEN: parse defensivo de `/person/{id}` com `combined_credits` e `translations`
- [x] RED/GREEN: datasource e repositório, num pedido só

### Estado e tela
- [x] Override `pessoa.md` (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: estado da página
- [x] RED/GREEN: tela com os 4 estados, biografia recolhida, filmes e séries separados
- [x] RED/GREEN: leitor de tela e fonte 2x sem overflow

### Navegação
- [x] RED/GREEN: pessoa do elenco tocável, no filme e na série
- [x] RED/GREEN: rota da pessoa nas quatro origens, e a série aberta a partir de uma lista
- [x] REFACTOR

### Fechamento
- [x] `flutter analyze` e `flutter test`
- [x] Emulador, com a API real
- [x] `/revisar` (toca rede: `security-auditor`): nenhum bloqueante

### Achados do `/revisar` aceitos
- [x] RED/GREEN: "Ler mais" com o texto em negrito do Android
- [x] RED/GREEN: "Ele mesmo" e "Ela mesma" como participação
- [x] Teste da URL `h632`
- [x] Política de privacidade: as pessoas abertas, no item do `PLANO.md`
- [x] Apresentador com um papel só e pessoa adulta no `BACKLOG.md`

## Decisões
Segue as decisões [001](../decisoes/001-chave-tmdb-e-sessao.md), [008](../decisoes/008-sinopse-original-via-translations.md), [026](../decisoes/026-series-separadas-dos-filmes.md) e [027](../decisoes/027-recursos-do-tmdb.md). Mudou em relação ao proposto: a ordem é pelo número de votos, e não pela popularidade do TMDB, que premia o que está no ar. Nenhuma decisão nova.

## Commits
- `7fccd9c` docs: abre sessão 045
- `e3de7db` add: regra dos títulos da pessoa do elenco
- `86687b3` add: pessoa do TMDB com créditos e biografia traduzida
- `19c01f6` add: página da pessoa do elenco, aberta pelos Detalhes
- `0fb6fc5` fix: biografia cortada com o texto em negrito e demais achados do /revisar da 045

## Notas
- **Emulador (16/12, sem conta, API real, Api34_Phone):** Tigre de Papel, elenco, Scarlett Johansson: foto, biografia em português, filmes do mais votado e séries sem os programas de entrevista; "Ler mais" abre inteira; fonte 2x sem corte; o voltar devolve o filme na mesma rolagem.
- **Não conferido no emulador:** TalkBack, pessoa sem biografia em português, apresentador e a navegação a partir da Estante e de uma lista com login (cobertas por teste).
- **Séries a partir de uma lista:** a rota da lista só tinha filmes; agora tem também a série e a pessoa, porque um filme leva ao ator, e o ator, à série.
- **`/revisar`:** os achados foram aceitos ou mandados ao backlog sem perguntar um a um, porque o usuário pediu para seguir sozinho pelas sessões.
- **Fechamento:** lockfile, l10n, format, analyze, 2588 testes do Flutter, 414 das regras e da limpeza no emulador e gitleaks conferidos localmente, porque o GitHub Actions continua travado.
