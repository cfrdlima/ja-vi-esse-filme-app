# Sessão 043 — Fase 6: Classificação indicativa do Brasil

**Data**: 2026-12-16 · **Branch**: `feature/043-classificacao-indicativa` · **Status**: fechada em 2026-12-16

## Objetivo
Mostrar no cabeçalho dos Detalhes do filme e da série a classificação indicativa do Brasil, em texto claro ("Livre para todos", "A partir de 12 anos"). Sem dado do Brasil, a linha some.

## Checklist

### Domínio e dados
- [x] Confirmar a faixa de 6 anos numa fonte oficial
- [x] RED/GREEN: classificação a partir do texto do TMDB, com a autoclassificação ("A12") igual à oficial e valor desconhecido sem classificação
- [x] RED/GREEN: filme, `release_dates` do `BR`: vale a do cinema; sem ela, a mais restritiva
- [x] RED/GREEN: série, `content_ratings` do `BR`
- [x] RED/GREEN: os dois no mesmo pedido dos detalhes

### Tela
- [x] Override `detalhes.md` atualizado (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: linha no cabeçalho do filme e da série; some sem dado
- [x] RED/GREEN: leitor de tela e fonte 2x sem overflow
- [x] REFACTOR

### Fechamento
- [x] `flutter analyze` e `flutter test`
- [x] Emulador: filme e série com classificação, título sem classificação, fonte grande; conferir os valores do `BR` na API real
- [x] `/revisar` (toca rede: `security-auditor`): nenhum achado de segurança, uma sugestão de teste

### Achados do `/revisar` aceitos
- [x] Teste da autoclassificação em todas as faixas

## Decisões
Segue as decisões [001](../decisoes/001-chave-tmdb-e-sessao.md), [026](../decisoes/026-series-separadas-dos-filmes.md) e [027](../decisoes/027-recursos-do-tmdb.md). Aprovado pelo usuário: texto por extenso no lugar do selo, a classificação do cinema primeiro (sem ela, a mais restritiva) e "A12" igual a "12". Nenhuma decisão nova.

## Commits
- `7d9076d` docs: abre sessão 043
- `4662f2a` add: classificação indicativa do Brasil no pedido dos detalhes
- `4133c47` docs: override dos Detalhes com a classificação indicativa
- `7243974` add: classificação indicativa no cabeçalho dos Detalhes
- `2c68497` docs: teste da classificação indicativa no emulador
- `c32cb74` test: autoclassificação em todas as faixas de idade
- `4177fbf` docs: achado do /revisar da 043 tratado

## Notas
- **Faixa de 6 anos:** existe desde outubro de 2025 e vale para filmes e séries ([Agência Gov](https://agenciagov.ebc.com.br/noticias/202510/mjsp-lanca-nova-faixa-etaria-e-amplia-regras-da-classificacao-indicativa-para-o-ambiente-digital)).
- **Emulador (16/12, sem conta, API real):** os dois `append_to_response` funcionam. Nos 9 primeiros filmes em alta, todos têm classificação (12, 14, 16 e 18); nas 9 séries, 5 têm (16 e 18) e em 4 a linha some (Eşref Tek, Signal, Harry Potter e 新聊斋). Toy Story mostra "Livre para todos", também com a fonte 2x sem corte. O rótulo do leitor de tela aparece na árvore de acessibilidade.
- **Não conferido no emulador:** TalkBack, as faixas de 6 e 10 anos, a autoclassificação ("A12") e se as 4 séries não têm o dado ou têm um valor que o app não reconhece (a resposta crua não foi lida).
- **Emulador Api34_Phone:** a GPU padrão sem janela cai com falha de segmentação; `-gpu swangle_indirect` funciona.
- **Fechamento:** format, analyze, 2479 testes do Flutter, 414 das regras e da limpeza no emulador, lockfile, l10n e gitleaks (8.30.0) conferidos localmente, porque o GitHub Actions continua travado.
