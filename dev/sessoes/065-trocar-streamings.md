# Sessão 065 — Trocar os serviços pelo botão "Meus streamings"

**Data**: 2026-12-21 · **Branch**: `feature/065-trocar-streamings` · **Status**: aberta

## Objetivo
Depois da primeira escolha, o chip "Meus streamings" só liga e desliga o filtro, e trocar os serviços pede ir ao Perfil. Com o filtro ligado, um botão "Trocar serviços" ao lado do chip passa a abrir a escolha, na Buscar e no sorteio.

## Checklist
- [x] **Botão "Trocar serviços"** (serve filmes, séries e sorteio)
  - [x] RED/GREEN: abre a escolha sem ligar nem desligar o filtro
  - [x] RED/GREEN: aparece sempre que há serviço escolhido, também com o filtro desligado (achado 7 da revisão)
  - [x] REFACTOR: `MyStreamingsChip` virou `MyStreamingsFilter`, que entrega os chips à tela por `builder`
- [x] Guarda: na volta, uma atualização só; sem mudança, nenhuma; desmarcar todos desliga o filtro
- [x] Testes com as rotas de verdade: grade, sorteio e toque duplo
- [x] Acessibilidade: fonte normal e 2x em 320dp; o foco vai para o chip quando o botão some
- [x] O texto da escolha cita também o sorteio
- [x] Overrides `streamings.md`, `buscar.md` e `sortear.md`
- [ ] Tríade: `flutter analyze` e `flutter test` verdes; falta o emulador com a versão final
- [x] `/revisar`: `code-reviewer` sem bloqueantes; os 7 achados aceitos pelo usuário e tratados. O `security-auditor` não se aplica: o diff não toca auth, storage, rede, config nem URLs

## Decisões

## Commits

## Notas
- Pedidos do usuário em 2026-12-21, depois de testar o app. Os outros dois ficam para as próximas sessões:
  - 066: no sorteio, todos os filtros da Buscar;
  - 067: comentário curto da própria pessoa embaixo da nota, com decisão própria (a 018 o deixou de fora), regras do Firestore e política de privacidade.
