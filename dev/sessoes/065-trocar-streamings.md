# Sessão 065 — Trocar os serviços pelo botão "Meus streamings"

**Data**: 2026-12-21 · **Branch**: `feature/065-trocar-streamings` · **Status**: fechada em 2026-12-21

## Objetivo
Depois da primeira escolha, o chip "Meus streamings" só liga e desliga o filtro, e trocar os serviços pede ir ao Perfil. Um botão "Trocar serviços" ao lado do chip, visível sempre que há serviço escolhido, passa a abrir a escolha, na Buscar e no sorteio.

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
- [x] Tríade: `flutter analyze` sem issues, 2984 testes verdes e emulador com a versão final (sorteio com o filtro desligado e `.maestro/sem-conta.yaml`)
- [x] `/revisar`: `code-reviewer` sem bloqueantes; os 7 achados aceitos pelo usuário e tratados. O `security-auditor` não se aplica: o diff não toca auth, storage, rede, config nem URLs

## Decisões
Nenhuma nova; segue a [028](../decisoes/028-meus-streamings-no-aparelho.md).

- **O botão não depende do filtro ligado.** Na primeira versão, dependia, e trocar os serviços no sorteio ainda custava ligar o filtro, que sorteia outro título: a queixa do usuário.
- **Trocar com o filtro desligado não o liga**, para não sortear de novo.

## Commits
- `b07ba99` add: botão de trocar os serviços ao lado do filtro ligado
- `fe754ea` docs: abre sessão 065 e anota testes dependentes de ordem
- `7e81919` fix: trocar os serviços não depende do filtro ligado
- `3ec23b4` docs: checklist da sessão 065 após a revisão

## Notas
- Dois testes do grupo "pouca altura" da Descobrir dependem da ordem. O primeiro falha sozinho também na `main` de antes da sessão. Foi para o backlog.
- A suíte foi dividida em três grupos de arquivos rodando ao mesmo tempo (cerca de 50 s).
- Pedidos do usuário em 2026-12-21, depois de testar o app. Os outros dois ficam para as próximas sessões:
  - 066: no sorteio, todos os filtros da Buscar;
  - 067: comentário curto da própria pessoa embaixo da nota, com decisão própria (a 018 o deixou de fora), regras do Firestore e política de privacidade.
