# Sessão 068 — Entrega da 0.4.0

**Data**: 2026-12-21 · **Branch**: `feature/068-entrega-0-4-0` · **Status**: fechada em 2026-12-21

## Objetivo
Publicar as regras do Firestore e a política 2.5, e gerar o APK release com as sessões 064 a 067.

## Checklist
- [x] Regras com o `comment` publicadas no Firebase, antes do APK
- [x] Política 2.5 e página da exclusão da conta publicadas
- [x] Versão `0.4.0+4` e APK release assinado com o certificado registrado
- [x] Emulador: atualização por cima da 0.3.0 e `.maestro/sem-conta.yaml` na versão release

## Decisões
Segue as decisões [006](../decisoes/006-politica-de-privacidade-publica.md), [024](../decisoes/024-assinatura-de-release.md), [025](../decisoes/025-uso-da-familia-sem-loja.md) e [029](../decisoes/029-comentario-no-assistido.md). Nenhuma decisão nova.

## Commits
- `ae28b8a` chore: versão 0.4.0

## Notas
- **Regras:** `firebase deploy --only firestore:rules --project ja-vi-esse-filme --account` da conta dona, com o ok do usuário, depois de um `--dry-run`.
- **Política 2.5:** publicada em 21/12 com o ok do usuário, commit `a464833` do repositório de suporte, sem os comentários internos, gitleaks limpo e as duas páginas conferidas no ar.
- **APK:** 0.4.0 (versionCode 4), mesmo certificado da 0.3.0, SHA-256 do arquivo `0d114de209015ecc367084a4ac49ec227673fa886c4d916e0a90eb8c999d8c25`. Fica fora do repositório, com os símbolos guardados ao lado.
- **Emulador (Pixel_9_Pro, release):** atualizou por cima da 0.3.0, e o fluxo sem conta do Maestro passou, sem crash do app. No Api34_Phone (2 GB), o próprio Android do emulador caiu no meio do fluxo, e por isso o outro foi usado.
- **Não conferido:** login, Estante, comentário e App Check na versão release, que pedem um aparelho de verdade.
- **Instalar em todos os aparelhos antes de alguém comentar** (decisão 029).
- **Sem `/revisar`:** só a versão e o comentário interno da política mudaram.
