# Sessão 036 — Plano para uso da família e decisão das séries

**Data**: 2026-12-15 · **Branch**: `feature/036-plano-familia-e-series` · **Status**: fechada (2026-12-15)

## Objetivo
Replanejar o app para uso da família (APK direto, uma conta Google por pessoa), sem loja, e decidir como as séries entram no app e no Firestore. Sessão só de documentação: o código das séries começa na 037.

## Checklist

### Uso da família, sem loja
- [x] Decisão 025: uso da família por APK direto, sem loja. O que muda na 024 (sem Play App Signing, a chave de upload passa a ser a chave definitiva do app, e perdê-la impede atualizar sem desinstalar), na 001 (proxy) e na prova de rede com conta, que deixa de ser portão
- [x] Conferir na documentação oficial a regra atual de verificação de desenvolvedor do Android para APK fora da loja no Brasil, e registrar como instalar e atualizar

### Séries
- [x] Conferir na documentação do TMDB os endpoints e campos de séries (`/tv/popular`, `/search/tv`, `/tv/{id}`)
- [x] Decisão 026: séries no app (marcação da série inteira, documento no Firestore, Estante, listas e organização do código)

- [x] Levantar os endpoints do TMDB e escolher os recursos para filmes e séries (decisão 027, pedido do usuário)

### Plano
- [x] `PLANO.md`: itens de loja fora do caminho e a ordem nova, um item por sessão (os ciclos TDD entram no log de cada uma)
- [x] `CLAUDE.md`: ajustar o que as decisões mudarem
- [x] `/fechar-sessao`. **Mudou:** sem `/revisar`, porque a sessão só tem documentação

## Decisões
- [025 — Uso da família por APK direto, sem loja](../decisoes/025-uso-da-familia-sem-loja.md)
- [026 — Séries separadas dos filmes](../decisoes/026-series-separadas-dos-filmes.md)
- [027 — Quais recursos do TMDB entram no app](../decisoes/027-recursos-do-tmdb.md)

## Commits
- 185fdf3 docs: decisões 025 a 027, uso da família, séries e recursos do TMDB
- 4b91bfd docs: plano refeito com séries e recursos do TMDB

## Notas
- Pedido do usuário (2026-12-15): app robusto, com as features funcionando e com séries. Para uso da família.
- Pedido do usuário (2026-12-15): filmes e séries separados no Descobrir e na Estante, com a interface mais simples possível. Por isso a coleção própria de séries, e não a `movies` com prefixo no id.
- Fechamento, equivalente local do CI (Actions travado): format sem mudança, `flutter analyze --fatal-infos` limpo, 2141 testes verdes e gitleaks sem vazamento. Os testes das regras do Firestore não rodaram, porque `firestore/` e `firestore.rules` não mudaram.
- Pendente com o usuário: cópia do keystore e da senha fora da máquina, e a conta de distribuição limitada antes da entrega.
