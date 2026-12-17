# Sessão 062 — Fotos

**Data**: 2026-12-16 · **Branch**: `feature/062-fotos` · **Status**: fechada em 2026-12-16

## Objetivo
Os Detalhes do filme e da série mostram fotos, que abrem em tela cheia.

## Checklist
- [x] `images` no pedido dos detalhes e no parse, sem texto e com teto: RED / GREEN
- [x] Faixa "Fotos" e tela cheia: RED / GREEN
- [x] Overrides, emenda na 027, política 2.4 e Maestro

## Decisões
- Emenda na [027](../decisoes/027-recursos-do-tmdb.md): a galeria entra, com até dez fotos sem texto, no mesmo pedido dos detalhes.
- Sem zoom na tela cheia: o gesto brigaria com o de passar a foto.

## Commits
- `0f2fc72` test: fotos nos Detalhes (RED)
- `9a4782f` add: fotos do filme e da série nos Detalhes
- `e987e20` fix: política e testes das fotos

## Notas
- Emulador Api34_Phone: `.maestro/sem-conta.yaml` em 1.0x e 1.5x contra o TMDB real, com filme e série.
- `security-auditor`: aprovado. Corrigidos a política (primeiras fotos baixadas ao abrir, fotos no cache, filmes conferidos no sorteio e uso das marcas nele) e três comportamentos sem teste, conferidos por mutação.
- Política 2.4 continua rascunho: publicar pede o ok do usuário.
