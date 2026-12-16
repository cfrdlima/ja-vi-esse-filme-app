# Sessão 042 — Fase 6: Onde assistir no Brasil

**Data**: 2026-12-16 · **Branch**: `feature/042-onde-assistir` · **Status**: aberta

## Objetivo
Mostrar nos Detalhes do filme e da série, logo depois das marcas, onde o título está disponível no Brasil, com a atribuição ao JustWatch. Sem dado do Brasil, a seção some.

## Checklist

### Domínio e dados
- [ ] RED/GREEN: provedores em três grupos ("Na assinatura", "De graça", "Alugar ou comprar"), sem repetidos no grupo e na ordem do TMDB
- [ ] RED/GREEN: parse defensivo de `watch/providers` (sem `BR`, lista nula, provedor sem nome ou id, logo inválido)
- [ ] RED/GREEN: `watch/providers` no mesmo pedido dos detalhes, no filme e na série
- [ ] RED/GREEN: logo com host fixo e caminho validado

### Tela
- [ ] Override `detalhes.md` atualizado (consulta à `ui-ux-pro-max`)
- [ ] RED/GREEN: seção depois das marcas, com logo, nome, placeholder e crédito ao JustWatch; some sem dado
- [ ] RED/GREEN: leitor de tela e fonte 2x sem overflow
- [ ] RED/GREEN: crédito ao JustWatch na tela Sobre
- [ ] REFACTOR

### Fechamento
- [ ] `flutter analyze` e `flutter test`
- [ ] Emulador: filme e série com provedores, título sem provedor, fonte grande; confirmar o `append_to_response` na API real
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões
Segue as decisões [001](../decisoes/001-chave-tmdb-e-sessao.md), [009](../decisoes/009-url-launcher-e-links-externos.md), [026](../decisoes/026-series-separadas-dos-filmes.md) e [027](../decisoes/027-recursos-do-tmdb.md). Escolhas do usuário nesta sessão: três grupos, e provedores só informativos, sem toque.

## Commits

## Notas
