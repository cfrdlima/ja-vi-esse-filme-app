# Sessão 043 — Fase 6: Classificação indicativa do Brasil

**Data**: 2026-12-16 · **Branch**: `feature/043-classificacao-indicativa` · **Status**: aberta

## Objetivo
Mostrar no cabeçalho dos Detalhes do filme e da série a classificação indicativa do Brasil, em texto claro ("Livre para todos", "A partir de 12 anos"). Sem dado do Brasil, a linha some.

## Checklist

### Domínio e dados
- [ ] Confirmar a faixa de 6 anos numa fonte oficial
- [ ] RED/GREEN: classificação a partir do texto do TMDB, com a autoclassificação ("A12") igual à oficial e valor desconhecido sem classificação
- [ ] RED/GREEN: filme, `release_dates` do `BR`: vale a do cinema; sem ela, a mais restritiva
- [ ] RED/GREEN: série, `content_ratings` do `BR`
- [ ] RED/GREEN: os dois no mesmo pedido dos detalhes

### Tela
- [ ] Override `detalhes.md` atualizado (consulta à `ui-ux-pro-max`)
- [ ] RED/GREEN: linha no cabeçalho do filme e da série; some sem dado
- [ ] RED/GREEN: leitor de tela e fonte 2x sem overflow
- [ ] REFACTOR

### Fechamento
- [ ] `flutter analyze` e `flutter test`
- [ ] Emulador: filme e série com classificação, título sem classificação, fonte grande; conferir os valores do `BR` na API real
- [ ] `/revisar` (toca rede: `security-auditor`)

## Decisões

## Commits

## Notas
