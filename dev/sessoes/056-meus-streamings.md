# Sessão 056 — Nos meus streamings

**Data**: 2026-12-16 · **Branch**: `feature/056-meus-streamings` · **Status**: fechada em 2026-12-16

## Objetivo
A pessoa escolhe uma vez os serviços que assina, e a grade de gêneros mostra só o que eles têm no Brasil, por assinatura ou de graça.

## Checklist
- [x] `TitleFilter` e `discoverQuery` com os serviços: RED / GREEN
- [x] Lista de serviços do TMDB, de filmes e de séries juntos: RED / GREEN
- [x] Escolha guardada no aparelho e o estado dela: RED / GREEN
- [x] Tela "Meus streamings" e entrada no Perfil: RED / GREEN
- [x] Chip "Meus streamings" na grade: RED / GREEN
- [x] Decisão, overrides, política 2.4 e Maestro

## Decisões
- [028](../decisoes/028-meus-streamings-no-aparelho.md): a escolha fica no aparelho, e a lista de serviços vem do TMDB.
- Dependência nova, já prevista na stack: `shared_preferences`.

## Commits
- `a195375` test: filtro pelos serviços de streaming (RED)
- `10e5cb2` add: filtro Meus streamings na grade de gêneros
- `4b8cc24` test: fluxo do Maestro com Meus streamings

## Notas
- Emulador Api34_Phone: `.maestro/sem-conta.yaml`, com a escolha e o filtro, em 1.0x e 1.5x.
- Uma abertura em tela preta no meio dos testes era do roteiro: limpar os dados com o app aberto fez o Android matar o processo novo. O roteiro agora fecha o app antes.
- `code-reviewer` (também olhou a privacidade): sem bloqueantes. Corrigidos: gravações sobrepostas com falha, toque antes da leitura, um pedido por marca com a grade escondida, tabela da política e testes que faltavam. Aceito e registrado na 028: serviço que sai da lista do TMDB.
- O Perfil volta ao alto depois de excluir a conta: com uma linha a mais, o aviso nascia fora da tela.
- Política 2.4 continua rascunho, sem publicar.
