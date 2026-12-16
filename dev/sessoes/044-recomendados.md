# Sessão 044 — Fase 6: Recomendados nos Detalhes

**Data**: 2026-12-16 · **Branch**: `feature/044-recomendados` · **Status**: aberta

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
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
- **Emulador (16/12, sem conta, API real, Api34_Phone):** o `append_to_response` com `recommendations` e `similar` funciona no filme e na série. Quarteto Fantástico, Eternos e Vingadores empilhados voltam um a um; a pilha sobrevive à troca de aba; tocar na aba aberta volta à raiz; o toque duplo abre uma tela só. Fonte 2x sem corte.
- **Não conferido no emulador:** a reserva dos Semelhantes na API real (a tela não diz de onde veio a lista; coberta só por teste), TalkBack e a navegação a partir da Estante e de uma lista com login (cobertas por teste do router).
- **Contrato:** a documentação do TMDB descreve os campos de `/tv/{id}/similar`, mas não os de `/movie/{id}/recommendations`. O parse é o mesmo das outras listas, defensivo.
