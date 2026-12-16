# Sessão 051 — Fase 7: Testes no emulador com o Maestro

**Data**: 2026-12-16 · **Branch**: `feature/051-maestro` · **Status**: fechada em 2026-12-16

## Objetivo
Guardar no repositório fluxos do Maestro que percorrem o app no emulador, sem conta e com conta, e conferir com eles o que as sessões 047 a 050 deixaram só em teste. Registrar a publicação da política 2.3.

## Checklist
- [x] Política 2.3 publicada (decisão 006), com a confirmação do usuário
- [x] `.maestro/sem-conta.yaml`: Descobrir, gêneros, busca, Detalhes, pessoa, saga e temporadas
- [x] `.maestro/com-conta.yaml`: abas da Estante, marca, nota, lista, dica e limpeza do que criou
- [x] Os dois fluxos com a fonte normal e com 1,5x
- [x] Sem e-mail nem `uid` nos arquivos

## Decisões
Segue as decisões [006](../decisoes/006-politica-de-privacidade-publica.md) e [020](../decisoes/020-piso-de-acessibilidade-nos-testes.md). Nenhuma decisão nova.

## Commits
- `94562c2` test: fluxos do Maestro sem conta e com conta

## Notas
- **Maestro (16/12, 2.10.0, Pixel_9_Pro, API 36, build debug, TMDB e Firebase reais):** os dois fluxos passaram com a fonte normal e com 1,5x. A conta foi escolhida pelo usuário. O filme e a lista do teste foram apagados no fim.
- **Falhas no caminho, as duas dos fluxos e não do app:** o rótulo das estrelas é "Sem nota, Sua nota"; com a fonte grande, "Sinopse" fica abaixo da dobra.
- **Com isso, conferidas no emulador as telas com conta da 050:** quatro abas inteiras com 1,5x, nota escrita, dica da lista e textos novos.
- **Não coberto:** build release, offline, logout e TalkBack.
- **Política 2.3:** publicada no repositório de suporte, commit `ee986ac`, sem comentários internos, gitleaks limpo e página conferida no ar.
- **Sem `/revisar`:** nenhum código do app mudou.
