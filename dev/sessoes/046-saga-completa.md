# Sessão 046 — Fase 6: A saga completa

**Data**: 2026-12-16 · **Branch**: `feature/046-saga-completa` · **Status**: aberta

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

## Commits

## Notas
