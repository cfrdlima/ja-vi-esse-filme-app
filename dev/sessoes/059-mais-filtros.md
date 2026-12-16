# Sessão 059 — Mais filtros

**Data**: 2026-12-16 · **Branch**: `feature/059-mais-filtros` · **Status**: fechada em 2026-12-16

## Objetivo
A grade de um gênero ganha década e, só nos filmes, duração e classificação indicativa, atrás de um "Mais filtros" para a barra continuar curta.

## Checklist
- [x] Década e classificação no `TitleFilter` e no `discoverQuery`: RED / GREEN
- [x] "Mais filtros" na barra, com os filtros de cada tipo: RED / GREEN
- [x] Overrides, política 2.4 e Maestro

## Decisões
- Nos filmes, década, duração e classificação ficam atrás de "Mais filtros"; nas séries, só a década, à vista. Motivos em `design-system/ja-vi-esse-filme/pages/buscar.md`.

## Commits
- `639469c` test: década, duração e classificação nos filtros (RED)
- `a5923a9` add: filtros de década, duração e classificação
- `ef4a893` test: ligação e foco dos filtros novos (RED)
- `39f778f` fix: foco vai para o primeiro filtro que aparece

## Notas
- Emulador Api34_Phone: `.maestro/sem-conta.yaml` em 1.0x e 1.5x contra o TMDB real; depois do ajuste do foco, de novo em 1.0x. Seis filmes abertos com "Anos 1990" e "Até 12 anos" respeitaram os dois.
- `code-reviewer`: corrigidos o foco que se perdia em "Mais filtros" e a falta de testes da ligação dos filtros.
- Limite aceito: a duração na grade segue o filtro do TMDB, que deixa passar filmes um pouco acima do escolhido.
- Não conferido: se `certification.lte=12` inclui os filmes com autoclassificação ("A12"). Se não incluir, eles somem da grade filtrada.
- Política 2.4 continua rascunho, sem publicar.
