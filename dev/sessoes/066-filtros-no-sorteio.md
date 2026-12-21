# Sessão 066 — Os filtros da Buscar no sorteio

**Data**: 2026-12-21 · **Branch**: `feature/066-filtros-no-sorteio` · **Status**: fechada

## Objetivo
O sorteio ("O que ver hoje?") só filtra por streamings, gênero e, nos filmes, duração. Passa a ter todos os filtros da Buscar, com a mesma barra.

## Checklist
- [x] **Barra de filtros da Buscar no sorteio** (`TitleFiltersBar`)
  - [x] RED: streamings, gênero, país e nota à vista; o resto em "Mais filtros"; estúdio, duração e idade só em filmes, emissora só em séries
  - [x] RED: a nota começa em "7 ou mais" e pode ser trocada ou tirada
  - [x] GREEN
  - [x] REFACTOR: `kind` no lugar de `withRuntime`
- [x] Guarda: "Limpar filtros" volta para a nota 7
- [x] Acessibilidade: "Mais filtros" aberto com fonte 2x em 320dp
- [x] Override `sortear.md` e fluxo do Maestro
- [x] Tríade: `flutter analyze`, `flutter test` e emulador
- [x] `/revisar`
- [x] Achados da revisão (sem bloqueantes; o usuário aceitou os 8)
  - [x] Só estreados e com pelo menos 50 votos, com qualquer nota (`knownOnly`); a Buscar não muda
  - [x] Política de privacidade 2.5 no repositório, com guarda no teste
  - [x] "Sortear outro" rola até o sorteado quando ele fica abaixo da dobra
  - [x] Router: filtros de série no sorteio das séries, e de filme no dos filmes
  - [x] Classificação conferida nos Detalhes, junto da duração (`FitsDetails`)
  - [x] O limite de 20 pulados só relaxa o já visto, nunca o que não cabe nas escolhas
  - [x] "Limpar filtros" partindo de outra nota

## Decisões
Nenhuma nova em `dev/decisoes/`.

- **Título sem data de estreia não é sorteado**: não dá para saber se já saiu.
- **Trocar um filtro não rola a tela**: a pessoa pode querer escolher outro em seguida.
- **Depois de 20 títulos que não cabem nas escolhas, o sorteio mostra o vazio**, em vez de um filme fora delas.

## Commits
- `9b7235d` add: filtros da Buscar no sorteio
- `ccf7e9a` docs: abre sessão 066
- `4643033` docs: política 2.5 com os filtros do sorteio
- `d56dbd3` fix: sorteio só com estreados e conhecidos, e rolagem até o resultado

## Notas
- **A política 2.5 ainda não foi publicada.** Sai uma vez só, depois da 067 e antes do APK, com a vigência acertada.
- Emulador: fluxo sem conta e fluxo dos filtros, inclusive com a fonte 2x. O `com-conta.yaml` não foi rodado, porque escreve no Firebase real.
