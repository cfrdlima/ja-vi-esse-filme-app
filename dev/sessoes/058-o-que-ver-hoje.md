# Sessão 058 — O que ver hoje?

**Data**: 2026-12-16 · **Branch**: `feature/058-o-que-ver-hoje` · **Status**: fechada em 2026-12-16

## Objetivo
Um botão no Descobrir sorteia um filme ou uma série bem avaliados que a pessoa ainda não viu, com gênero, duração e "Meus streamings" à escolha.

## Checklist
- [x] Duração no `TitleFilter` e no `discoverQuery`: RED / GREEN
- [x] Sorteio no domínio, pulando o que já foi visto e o que já saiu: RED / GREEN
- [x] Estado e tela do sorteio: RED / GREEN
- [x] Botão no Descobrir e rotas: RED / GREEN
- [x] Duração real conferida nos Detalhes: RED / GREEN
- [x] Overrides, política 2.4 e Maestro

## Decisões
- O sorteio aceita só nota 7 ou mais no TMDB, entre as 10 primeiras páginas de popularidade, e pula o que tem a marca Já vi. Regras da tela em `design-system/ja-vi-esse-filme/pages/sortear.md`.
- A duração escolhida é conferida nos Detalhes do filme: o filtro `with_runtime` do TMDB devolveu um filme de 2h05 num pedido de até 90 minutos.

## Commits
- `b4a0fdd` test: sorteio do que ver hoje (RED)
- `928eaaf` add: O que ver hoje? sorteia um título bem avaliado
- `587e3ed` test: duração real no sorteio (RED)
- `c5ea259` test: achados da revisão do sorteio (RED)
- `6a1645a` fix: botões fixos, duração real e sorteio abandonado

## Notas
- Emulador Api34_Phone: `.maestro/sem-conta.yaml`, com o sorteio, em 1.0x e 1.5x contra o TMDB real. Depois da conferência, cinco durações sorteadas com "Até 1h30" ficaram todas abaixo de 90 minutos.
- `code-reviewer`: sem bloqueantes; corrigidos os botões que saíam do lugar, as leituras do sorteio abandonado, a repetição imediata e os testes que faltavam.
- Aceito: até 20 consultas em série à Estante por sorteio, para quem já viu muita coisa. Com rede lenta, a espera cresce.
- O sorteio com conta (pular o Já vi) foi testado só com fakes, não no aparelho.
- Política 2.4 continua rascunho, sem publicar.
