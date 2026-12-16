# Sessão 045 — Fase 6: Página do ator

**Data**: 2026-12-16 · **Branch**: `feature/045-pagina-do-ator` · **Status**: aberta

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

## Commits

## Notas
