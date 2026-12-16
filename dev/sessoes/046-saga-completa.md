# Sessão 046 — Fase 6: A saga completa

**Data**: 2026-12-16 · **Branch**: `feature/046-saga-completa` · **Status**: fechada em 2026-12-16

## Objetivo
Mostrar nos Detalhes do filme todos os filmes da coleção dele, na ordem de lançamento, com o filme aberto marcado. Tocar num deles abre os Detalhes dele.

## Checklist

### Domínio e dados
- [x] RED/GREEN: a saga em ordem de lançamento, sem data no fim, sem repetidos
- [x] RED/GREEN: `belongs_to_collection` nos detalhes, com parse defensivo
- [x] RED/GREEN: `/collection/{id}` no repositório

### Tela
- [x] Override `detalhes.md` (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: seção com carregando, erro e sucesso; some sem saga
- [x] RED/GREEN: leitor de tela e fonte 2x sem overflow
- [x] RED/GREEN: tocar empilha os Detalhes
- [x] REFACTOR

### Fechamento
- [x] `flutter analyze` e `flutter test`
- [x] Emulador, com a API real
- [x] `/revisar` (toca rede: `security-auditor`): nenhum bloqueante

### Achados do `/revisar` aceitos
- [x] Teste do caminho `/collection/{id}`
- [x] RED/GREEN: a fileira começa perto do filme aberto
- [x] RED/GREEN: `title` vazio usa o `name`
- [x] Política de privacidade: a coleção pedida sozinha, no item do `PLANO.md`

## Decisões
Segue as decisões [001](../decisoes/001-chave-tmdb-e-sessao.md) e [027](../decisoes/027-recursos-do-tmdb.md). A coleção vem num pedido à parte, com estado próprio, para uma falha nela não derrubar os Detalhes. Nenhuma decisão nova.

## Commits
- `6cdc99f` add: a saga completa nos Detalhes do filme
- `3e49f37` fix: saga começa no filme aberto e demais achados do /revisar da 046

## Notas
- **Emulador (16/12, sem conta, API real, Api34_Phone):** Duna: Parte Três mostra os três filmes na ordem, com o ano e "Este filme". A API responde os títulos da coleção em português.
- **Não conferido no emulador:** a seção com a fonte 2x e a rolagem inicial numa saga longa (cobertas por teste) e o TalkBack.
- **Contrato:** a documentação mostra `name` em `parts[]`; o parse aceita `title` e `name`.
- **`/revisar`:** achados aceitos sem perguntar, como na 045.
- **Fechamento:** lockfile, l10n, format, analyze, 2612 testes do Flutter, 414 das regras e da limpeza no emulador e gitleaks conferidos localmente, porque o GitHub Actions continua travado.
