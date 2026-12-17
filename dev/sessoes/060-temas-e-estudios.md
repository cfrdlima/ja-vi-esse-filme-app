# Sessão 060 — Temas e estúdios

**Data**: 2026-12-16 · **Branch**: `feature/060-temas-e-estudios` · **Status**: fechada em 2026-12-16

## Objetivo
Achar filmes e séries por tema (Natal, viagem no tempo, fatos reais) e por estúdio ou emissora, dentro do "Mais filtros".

## Checklist
- [x] Tema, estúdio e emissora no `TitleFilter` e no `discoverQuery`: RED / GREEN
- [x] Chips na barra, cada tipo com os seus: RED / GREEN
- [x] Cada opção conferida no app contra o TMDB real
- [x] Overrides, emenda na 027, política 2.4 e Maestro

## Decisões
- Emenda na [027](../decisoes/027-recursos-do-tmdb.md): tema, estúdio e emissora em listas fixas e traduzidas, como filtros da grade.

## Commits
- `efa6591` test: filtros de tema, estúdio e emissora (RED)
- `e471486` add: filtros de tema, estúdio e emissora
- `1936689` test: nomes, números e igualdade dos filtros (RED)
- `72a1dc3` fix: rótulos dos filtros cabem em tela estreita

## Notas
- As 43 opções foram conferidas no emulador contra o TMDB real, pelos títulos que cada uma traz. Os temas foram conferidos só nos filmes; as séries usam as mesmas palavras-chave.
- `.maestro/sem-conta.yaml` em 1.0x e 1.5x. Depois disso só mudaram dois rótulos encurtados e a ordem da lista.
- `security-auditor`: nenhum achado de segurança; corrigidos dois rótulos cortados em 320dp com fonte 2x e cobertos os nomes, os números e a igualdade dos filtros.
- Política 2.4 continua rascunho, sem publicar.
