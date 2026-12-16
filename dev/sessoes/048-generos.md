# Sessão 048 — Fase 6: Explorar por gênero

**Data**: 2026-12-16 · **Branch**: `feature/048-generos` · **Status**: aberta

## Objetivo
Na Buscar, antes de digitar, mostrar os gêneros de filmes ou de séries, conforme o seletor. Tocar num deles abre a grade dos títulos do gênero, por popularidade.

## Checklist

### Domínio e dados
- [x] RED/GREEN: `/discover/movie` e `/discover/tv` por gênero, com `include_adult=false`
- [x] RED/GREEN: página inválida recusada no repositório

### Tela
- [x] Override `buscar.md` (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: gêneros no inicial da Buscar, filmes e séries separados
- [x] RED/GREEN: grade do gênero com os 4 estados, leitor de tela e fonte 2x
- [x] RED/GREEN: rotas, título tocado e voltar
- [x] REFACTOR

### Fechamento
- [x] `flutter analyze` e `flutter test`
- [x] Emulador, com a API real
- [x] `/revisar` (toca rede: `security-auditor`): nenhum bloqueante

### Achados do `/revisar` aceitos
- [x] Teste com os ids de todos os gêneros
- [x] RED/GREEN: nomes curtos, que cabem no chip em 320dp com a fonte 2x
- [x] Teste de fechar o teclado ao arrastar os gêneros
- [x] "Cinema TV" fora da lista, registrado na decisão 027
- [x] Política de privacidade: os gêneros, no item do `PLANO.md`

## Decisões

## Commits

## Notas
