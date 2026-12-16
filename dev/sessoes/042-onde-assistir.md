# Sessão 042 — Fase 6: Onde assistir no Brasil

**Data**: 2026-12-16 · **Branch**: `feature/042-onde-assistir` · **Status**: fechada em 2026-12-16

## Objetivo
Mostrar nos Detalhes do filme e da série, logo depois das marcas, onde o título está disponível no Brasil, com a atribuição ao JustWatch. Sem dado do Brasil, a seção some.

## Checklist

### Domínio e dados
- [x] RED/GREEN: provedores em três grupos ("Na assinatura", "De graça", "Alugar ou comprar"), sem repetidos no grupo e na ordem do TMDB
- [x] RED/GREEN: parse defensivo de `watch/providers` (sem `BR`, lista nula, provedor sem nome ou id, logo inválido)
- [x] RED/GREEN: `watch/providers` no mesmo pedido dos detalhes, no filme e na série
- [x] RED/GREEN: logo com host fixo e caminho validado

### Tela
- [x] Override `detalhes.md` atualizado (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: seção depois das marcas, com logo, nome, placeholder e crédito ao JustWatch; some sem dado
- [x] RED/GREEN: leitor de tela e fonte 2x sem overflow
- [x] RED/GREEN: crédito ao JustWatch na tela Sobre
- [x] REFACTOR

### Fechamento
- [x] `flutter analyze` e `flutter test`
- [x] Emulador: filme e série com provedores, título sem provedor, fonte grande; confirmar o `append_to_response` na API real
- [x] `/revisar` (toca rede: `security-auditor`)

### Achados do `/revisar` aceitos
- [x] RED/GREEN: o plano com anúncios some quando o serviço principal está no mesmo grupo (pedido do usuário, visto no emulador)
- [x] Teste do logo do serviço na tela e da ordem dos três grupos
- [x] RED/GREEN: mais espaço entre os grupos que entre as linhas de um grupo
- [x] Comentários em até 80 colunas
- [x] Logos na política de privacidade: anotado no plano, para antes do próximo APK

## Decisões
Segue as decisões [001](../decisoes/001-chave-tmdb-e-sessao.md), [009](../decisoes/009-url-launcher-e-links-externos.md), [026](../decisoes/026-series-separadas-dos-filmes.md) e [027](../decisoes/027-recursos-do-tmdb.md). Escolhas do usuário nesta sessão: três grupos, e provedores só informativos, sem toque, e esconder o plano com anúncios quando o serviço principal está no mesmo grupo. Nenhuma decisão nova.

## Commits
- `05f95b0` docs: abre sessão 042
- `9f43b75` add: serviços de Onde assistir agrupados por forma de pagar
- `4da5374` add: onde assistir no Brasil no pedido dos detalhes
- `4a9ffed` docs: override dos Detalhes e da Sobre com onde assistir
- `c40bcc2` add: seção Onde assistir nos Detalhes e crédito ao JustWatch
- `c903d89` docs: teste de Onde assistir no emulador
- `b7915a8` docs: logos dos serviços na próxima versão da política
- `5799b99` fix: planos com anúncios repetidos e separação dos grupos em Onde assistir
- `7b2afd6` docs: achados do /revisar da 042 tratados

## Notas
- **Emulador (16/12, sem conta, API real):** o `append_to_response=watch/providers` funciona no filme e na série. Homem-Aranha e Batman (assinatura e aluguel), O Espetáculo Vai Começar e Signal (assinatura) mostram a seção; Vingadores: Doutor Destino e Eşref Tek, sem serviço no Brasil, não mostram. Fonte em 2x sem corte em Signal.
- **Não conferido no emulador:** TalkBack e o grupo "De graça", que nenhum título aberto tinha (só nos testes automáticos).
- O TMDB separa as variantes do mesmo serviço, com o nome em inglês ("Netflix Standard with Ads", "HBO Max Amazon Channel").
- **Depois das correções:** Signal mostra só Netflix, Amazon Prime Video e Tencent Video, e o crédito ao JustWatch foi conferido na tela Sobre. As correções não passaram por uma segunda revisão.
- **Pendente:** a política de privacidade com os logos, antes do próximo APK (no plano).
- **Fechamento:** format, analyze, 2442 testes do Flutter, 414 das regras e da limpeza no emulador, lockfile, l10n e gitleaks (8.30.0) conferidos localmente, porque o GitHub Actions continua travado.
