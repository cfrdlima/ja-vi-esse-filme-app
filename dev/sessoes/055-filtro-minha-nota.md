# Sessão 055 — Filtro pela sua nota na Estante

**Data**: 2026-12-16 · **Branch**: `feature/055-filtro-minha-nota` · **Status**: fechada em 2026-12-16

## Objetivo
Na aba Já vi da Estante, mostrar só os filmes ou as séries a partir de uma nota que a própria pessoa deu, da maior nota para a menor.

## Checklist
- [x] Consulta por nota no gateway e no repositório, com teste no emulador do Firestore: RED / GREEN
- [x] `ShelfTabNotifier` com a nota mínima: RED / GREEN
- [x] Chip "Sua nota" e vazio com "Limpar filtros": RED / GREEN
- [x] Emenda da decisão 014 e override `estante.md`

## Decisões
- Emenda na decisão [014](../decisoes/014-consulta-das-abas-da-estante.md): o filtro tem consulta própria, pela nota, sem índice composto.
- Com filtro, a ordem é da maior nota para a menor.

## Commits
- `4a5ca30` test: filtro pela própria nota na Estante (RED)
- `61eeefd` add: filtro pela própria nota na aba Já vi
- `1a06d54` fix: chip da nota fica à vista ao tirar o filtro

## Notas
- Emulador Pixel_9_Pro com a conta escolhida pelo usuário: `.maestro/com-conta.yaml`, já com o filtro, passou em 1.0x e 1.5x contra o Firestore real. Isso confirma que não falta índice.
- `security-auditor`: aprovado. O chip sumia enquanto a aba inteira voltava; corrigido depois do emulador, com teste automático.
- Sem `code-reviewer` nesta sessão.
- A política não muda: a nota já estava declarada, e o filtro não grava nada.
