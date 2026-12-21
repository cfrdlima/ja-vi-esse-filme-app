# Sessão 065 — Trocar os serviços pelo botão "Meus streamings"

**Data**: 2026-12-21 · **Branch**: `feature/065-trocar-streamings` · **Status**: aberta

## Objetivo
Depois da primeira escolha, o chip "Meus streamings" só liga e desliga o filtro, e trocar os serviços pede ir ao Perfil. Com o filtro ligado, um botão "Trocar serviços" ao lado do chip passa a abrir a escolha, na Buscar e no sorteio.

## Checklist
- [ ] **Botão "Trocar serviços"** (no `MyStreamingsChip`, que serve filmes, séries e sorteio)
  - [ ] RED: com o filtro ligado, o botão aparece e abre a escolha, sem desligar o filtro
  - [ ] RED: com o filtro desligado, o botão não aparece
  - [ ] GREEN: texto novo no ARB e o botão ao lado do chip
  - [ ] REFACTOR
- [ ] Guarda: na volta, a grade usa os serviços novos, com uma atualização só; desmarcar todos desliga o filtro
- [ ] Acessibilidade: alvo de 48dp, rótulo para o leitor de tela, fonte 2x em 320dp sem overflow
- [ ] Overrides `streamings.md`, `buscar.md` e `sortear.md`
- [ ] Tríade: `flutter analyze`, `flutter test` e emulador (Buscar e sorteio)
- [ ] `/revisar`

## Decisões

## Commits

## Notas
- Pedidos do usuário em 2026-12-21, depois de testar o app. Os outros dois ficam para as próximas sessões:
  - 066: no sorteio, todos os filtros da Buscar;
  - 067: comentário curto da própria pessoa embaixo da nota, com decisão própria (a 018 o deixou de fora), regras do Firestore e política de privacidade.
