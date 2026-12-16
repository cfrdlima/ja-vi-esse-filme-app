# Sessão 045 — Fase 6: Página do ator

**Data**: 2026-12-16 · **Branch**: `feature/045-pagina-do-ator` · **Status**: aberta

## Objetivo
Tocar numa pessoa do elenco abre a página dela, com foto, biografia e os filmes e séries em que atuou. Tocar num título abre os Detalhes dele, e o voltar devolve passo a passo.

## Checklist

### Domínio e dados
- [ ] RED/GREEN: regra dos títulos da pessoa (mais conhecidos primeiro, sem repetidos, teto de 30, participações só de reserva)
- [ ] RED/GREEN: parse defensivo de `/person/{id}` com `combined_credits` e `translations`
- [ ] RED/GREEN: datasource e repositório, num pedido só

### Estado e tela
- [ ] Override `pessoa.md` (consulta à `ui-ux-pro-max`)
- [ ] RED/GREEN: estado da página
- [ ] RED/GREEN: tela com os 4 estados, biografia recolhida, filmes e séries separados
- [ ] RED/GREEN: leitor de tela e fonte 2x sem overflow

### Navegação
- [ ] RED/GREEN: pessoa do elenco tocável, no filme e na série
- [ ] RED/GREEN: rota da pessoa nas quatro origens, e a série aberta a partir de uma lista
- [ ] REFACTOR

### Fechamento
- [ ] `flutter analyze` e `flutter test`
- [ ] Emulador, com a API real
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
