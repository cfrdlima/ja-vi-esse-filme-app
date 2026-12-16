# Sessão 049 — Fase 7: Política de privacidade 2.3

**Data**: 2026-12-16 · **Branch**: `feature/049-politica-2-3` · **Status**: fechada em 2026-12-16

## Objetivo
Atualizar a política de privacidade com o que os recursos da Fase 6 pedem ao TMDB e guardam no cache, antes do próximo APK.

## Checklist
- [x] Conferir no código o que cada recurso da Fase 6 envia e baixa
- [x] RED/GREEN: a política declara gêneros, pessoas, temporadas, coleções e logos
- [x] Versão 2.3, com o histórico (seção 12)
- [x] `flutter analyze` e `flutter test`
- [x] `/revisar` (`security-auditor`): aprovado, dois ajustes de redação aceitos
- [x] Cópia de publicação preparada e conferida localmente; publicar virou item próprio da Fase 7, porque depende da confirmação do usuário

## Decisões
Segue as decisões [006](../decisoes/006-politica-de-privacidade-publica.md) e [027](../decisoes/027-recursos-do-tmdb.md). Nenhuma decisão nova.

## Commits
- `2aa4c3e` docs: política 2.3 com os recursos da Fase 6
- `a811680` docs: grade da pessoa não é baixada de uma vez
- `ddfe69e` docs: ajustes da revisão na política 2.3

## Notas
- **Pendente:** a 2.3 **não está publicada**. A cópia, sem os comentários internos e com o gitleaks limpo, foi só preparada; publicar depende da confirmação do usuário.
- **Sem emulador:** a sessão só mudou texto de documentação e o teste dele.
- **Fechamento:** lockfile, l10n, format, analyze, 2679 testes do Flutter, 414 das regras e da limpeza no emulador e gitleaks conferidos localmente, porque o GitHub Actions continua travado.
