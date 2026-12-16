# Sessão 053 — Títulos em Inter negrito

**Data**: 2026-12-16 · **Branch**: `feature/053-fonte-dos-titulos` · **Status**: fechada em 2026-12-16

## Objetivo
Trocar a Playfair Display dos títulos pela Inter em negrito, a pedido do usuário, e tirar a fonte antiga do app.

## Checklist
- [x] RED: escala tipográfica, tema e licenças sem a Playfair
- [x] GREEN: `AppTypography`, `pubspec.yaml`, licenças e arquivos da fonte
- [x] `MASTER.md`, override da Sobre e README
- [x] Emulador: Descobrir, Detalhes e Estante, em 1.0x e 1.5x

## Decisões
- Pedido do usuário: a Playfair Display sai, e os títulos passam para a Inter em negrito (700). O `MASTER.md` foi atualizado. `headlineSmall` e `titleLarge`, que eram 600, também ficam em 700.

## Commits
- `2d42354` test: títulos em Inter negrito e sem a Playfair (RED)
- `37c946d` refactor: títulos em Inter negrito; Playfair sai do app

## Notas
- Os arquivos e a licença da Playfair saíram do app.
- Emulador (Api34_Phone, debug): Descobrir e Detalhes em 1.0x e 1.5x, Estante sem conta em 1.0x, sem corte de texto. O `.maestro/sem-conta.yaml` passou nas duas escalas.
- Não conferido: telas com conta. Os testes de widget delas passam.
- Sem `/revisar`: só a família e o peso dos títulos mudaram.
- Parâmetros dos filtros da próxima sessão conferidos na documentação de `/discover/movie` e `/discover/tv`.
