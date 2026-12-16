# Sessão 050 — Fase 7: Revisão de simplicidade

**Data**: 2026-12-16 · **Branch**: `feature/050-simplicidade` · **Status**: fechada em 2026-12-16

## Objetivo
Percorrer o app com a fonte grande, pensando em quem tem pouca prática com o celular, e corrigir o que confunde: o que parece botão e não é, opções demais numa tela, abas escondidas e textos com jargão.

## Checklist
- [x] Percorrer Descobrir, Buscar, Detalhes, Estante e Perfil sem conta, no emulador, com a fonte 1,5x
- [x] Ler todos os textos do app (`app_pt.arb`)
- [x] RED/GREEN: gêneros dos Detalhes em texto corrido, porque os rótulos eram iguais aos botões das marcas e não faziam nada
- [x] RED/GREEN: no máximo 3 trailers
- [x] RED/GREEN: abas da Estante sempre inteiras à vista, sem rolar, com qualquer fonte
- [x] RED/GREEN: textos sem "servidor", "tab" e "marca" onde dá para dizer mais simples
- [x] Overrides `detalhes.md`, `estante.md` e `perfil.md`
- [x] `flutter analyze` e `flutter test`
- [x] Emulador, sem conta
- [x] `/revisar`: nenhum bloqueante (a sessão não toca auth, storage nem rede)

### Achados do `/revisar` aceitos
- [x] RED/GREEN: dica visível de como tirar um filme da lista
- [x] RED/GREEN: valor da nota escrito ao lado das estrelas
- [x] RED/GREEN: vazios da Estante e da lista dizem o que fazer
- [x] "Marcas" fora dos textos visíveis; nome de lista em até duas linhas; `textScaler` do próprio `TabBar`

## Decisões
Segue as decisões [018](../decisoes/018-nota-e-data-em-que-assistiu.md), [025](../decisoes/025-uso-da-familia-sem-loja.md) e [026](../decisoes/026-series-separadas-dos-filmes.md). Nenhuma decisão nova. A meia estrela continua (decisão 018); o que mudou foi escrever o valor da nota.

## Commits
- `ab7ddca` fix: telas mais simples para quem tem pouca prática
- `0a66cfb` fix: achados do /revisar da 050

## Notas
- **Emulador (16/12, sem conta, API real, Api34_Phone, fonte 1,5x):** Descobrir, Detalhes, Estante sem conta, Perfil e Sobre percorridos antes das mudanças; Detalhes e Sobre, depois. Os ajustes do `/revisar` não passaram pelo emulador.
- **Não conferido no emulador:** tudo o que pede conta (abas da Estante, listas, dica de tirar o filme, nota escrita), porque o emulador não tem conta Google. Está coberto por teste, e vale olhar no aparelho da família.
- **Não mexido:** o texto do switch dos relatórios de erro é longo, mas é o consentimento (decisão 022).
- **Fechamento:** lockfile, l10n, format, analyze, 2695 testes do Flutter, 414 das regras e da limpeza no emulador e gitleaks conferidos localmente, porque o GitHub Actions continua travado.
