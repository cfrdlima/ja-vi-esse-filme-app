# Sessão 044 — Fase 6: Recomendados nos Detalhes

**Data**: 2026-12-16 · **Branch**: `feature/044-recomendados` · **Status**: fechada em 2026-12-16

## Objetivo
Mostrar no fim dos Detalhes uma fileira de pôsteres "Recomendados": filmes no filme, séries na série. Os Semelhantes do TMDB servem de reserva quando ela vem vazia. Tocar num pôster abre os Detalhes dele, e o voltar devolve o título anterior.

## Checklist

### Domínio e dados
- [x] RED/GREEN: regra dos recomendados: os Semelhantes só quando os Recomendados vêm vazios, sem o próprio título, sem repetidos e com teto de 15
- [x] RED/GREEN: filme, parse defensivo de `recommendations` e `similar` (bloco ausente, item sem id, item adulto)
- [x] RED/GREEN: série, o mesmo parse
- [x] RED/GREEN: os dois blocos no mesmo pedido dos detalhes, no filme e na série

### Tela
- [x] Override `detalhes.md` atualizado (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: fileira depois dos trailers, no filme e na série; some sem dado
- [x] RED/GREEN: leitor de tela e fonte 2x sem overflow
- [x] RED/GREEN: tocar empilha os Detalhes nas quatro origens (Descobrir, Buscar, Estante e lista), e o voltar devolve o título anterior
- [x] RED/GREEN: sem voo do pôster entre dois Detalhes (trocado em relação ao plano: no voltar, todos os títulos em comum das fileiras voariam juntos)
- [x] REFACTOR

### Achados do emulador
- [x] RED/GREEN: pôster de 132dp, para um sempre aparecer cortado na borda (com 120dp, em 411dp cabiam três exatos e nada mostrava que a fileira rola)

### Fechamento
- [x] `flutter analyze` e `flutter test`
- [x] Emulador: filme e série com recomendados, vários níveis de voltar, fonte grande; `append_to_response` confirmado na API real. Falta um título que use a reserva (ver Notas)
- [x] `/revisar` (toca rede: `security-auditor`): nenhum bloqueante

### Achados do `/revisar` aceitos
- [x] Teste do toque pelo leitor de tela no cartão
- [x] Teste do filme e da série levados no `extra`, para o pôster aparecer antes dos detalhes
- [x] Teste do caminho nas quatro origens
- [x] Comentário do `AppRoutes` com a Estante e as listas
- [x] Política de privacidade: imagens baixadas antes de rolar, no item do `PLANO.md`
- [x] Memória da pilha e renovação da Estante no `BACKLOG.md`

## Decisões
Segue as decisões [001](../decisoes/001-chave-tmdb-e-sessao.md), [026](../decisoes/026-series-separadas-dos-filmes.md) e [027](../decisoes/027-recursos-do-tmdb.md). Aprovado pelo usuário: a fileira depois dos trailers, com o nome abaixo do pôster, e o título "Recomendados" também para a reserva. Mudou durante a sessão: sem voo do pôster entre dois Detalhes e pôster de 132dp. Nenhuma decisão nova.

## Commits
- `0bb74cd` docs: abre sessão 044
- `30c50af` add: regra dos recomendados com os semelhantes de reserva
- `209f3ea` add: recomendados e semelhantes no pedido dos detalhes
- `46ca143` docs: override dos Detalhes com os recomendados
- `a233c67` add: fileira de recomendados nos Detalhes, com o voltar passo a passo
- `d0ece66` fix: recomendado cortado na borda, para a fileira parecer rolável
- `b5bc5b0` docs: teste dos recomendados no emulador
- `4bb6546` test: leitor de tela, pôster levado e origem nos recomendados
- `618749b` docs: achados do /revisar da 044 tratados

## Notas
- **Emulador (16/12, sem conta, API real, Api34_Phone):** o `append_to_response` com `recommendations` e `similar` funciona no filme e na série. Quarteto Fantástico, Eternos e Vingadores empilhados voltam um a um; a pilha sobrevive à troca de aba; tocar na aba aberta volta à raiz; o toque duplo abre uma tela só. Fonte 2x sem corte.
- **Não conferido no emulador:** a reserva dos Semelhantes na API real (a tela não diz de onde veio a lista; coberta só por teste), TalkBack e a navegação a partir da Estante e de uma lista com login (cobertas por teste do router).
- **Contrato:** a documentação do TMDB descreve os campos de `/tv/{id}/similar`, mas não os de `/movie/{id}/recommendations`. O parse é o mesmo das outras listas, defensivo.
- **Pendente:** a política de privacidade com o texto das imagens baixadas antes de rolar, antes do próximo APK (Fase 7 do plano).
- **Fechamento:** lockfile, l10n, format, analyze, 2531 testes do Flutter, 414 das regras e da limpeza no emulador e gitleaks (8.30.0) conferidos localmente, porque o GitHub Actions continua travado.
