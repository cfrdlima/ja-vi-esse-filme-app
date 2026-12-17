# Sessão 061 — Atores em alta

**Data**: 2026-12-16 · **Branch**: `feature/061-atores-em-alta` · **Status**: fechada em 2026-12-16

## Objetivo
A tela inicial da Buscar mostra os atores em alta na semana, para quem quer explorar sem digitar.

## Checklist
- [x] `/trending/person/week` no repositório de pessoas: RED / GREEN
- [x] Estado e faixa no inicial da Buscar: RED / GREEN
- [x] Overrides, emenda na 027, política 2.4 e Maestro

## Decisões
- Emenda na [027](../decisoes/027-recursos-do-tmdb.md): os atores em alta na semana entram no inicial da Buscar. Só nomes escritos no nosso alfabeto.

## Commits
- `3473667` test: atores em alta na Buscar (RED)
- `8056bf6` add: atores em alta na semana na Buscar
- `f359427` test: nomes legíveis e barra da Buscar (RED)
- `804336f` fix: só nomes legíveis em atores em alta
- `8a8e3fb` fix: barra da Buscar não muda de cor
- `6902904` test: espera do 429 nos atores em alta (RED)
- `77b3f86` fix: atores em alta respeitam a espera do 429

## Notas
- Emulador Api34_Phone: `.maestro/sem-conta.yaml` em 1.0x e 1.5x contra o TMDB real.
- `security-auditor`: corrigido o pedido que se repetia durante a espera de um 429, e a lista vazia que era pedida de novo.
- A barra "Buscar" mudava de cor ao rolar o inicial; corrigido.
- Política 2.4 continua rascunho, sem publicar.
