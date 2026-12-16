# Sessão 044 — Fase 6: Recomendados nos Detalhes

**Data**: 2026-12-16 · **Branch**: `feature/044-recomendados` · **Status**: aberta

## Objetivo
Mostrar no fim dos Detalhes uma fileira de pôsteres "Recomendados": filmes no filme, séries na série. Os Semelhantes do TMDB servem de reserva quando ela vem vazia. Tocar num pôster abre os Detalhes dele, e o voltar devolve o título anterior.

## Checklist

### Domínio e dados
- [ ] RED/GREEN: regra dos recomendados: os Semelhantes só quando os Recomendados vêm vazios, sem o próprio título, sem repetidos e com teto de 15
- [ ] RED/GREEN: filme, parse defensivo de `recommendations` e `similar` (bloco ausente, item sem id, item adulto)
- [ ] RED/GREEN: série, o mesmo parse
- [ ] RED/GREEN: os dois blocos no mesmo pedido dos detalhes, no filme e na série

### Tela
- [ ] Override `detalhes.md` atualizado (consulta à `ui-ux-pro-max`)
- [ ] RED/GREEN: fileira depois dos trailers, no filme e na série; some sem dado
- [ ] RED/GREEN: leitor de tela e fonte 2x sem overflow
- [ ] RED/GREEN: tocar empilha os Detalhes nas quatro origens (Descobrir, Buscar, Estante e lista), e o voltar devolve o título anterior
- [ ] RED/GREEN: voo do pôster sem tag repetida quando o mesmo título aparece de novo na pilha
- [ ] REFACTOR

### Fechamento
- [ ] `flutter analyze` e `flutter test`
- [ ] Emulador: filme e série com recomendados, um título que use a reserva, vários níveis de voltar, fonte grande; confirmar o `append_to_response` na API real
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
