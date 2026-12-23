# Sessão 071 — Sem desenhos animados no sorteio e na busca

**Data**: 2026-12-23 · **Branch**: `feature/071-sem-desenhos-animados` · **Status**: fechada em 2026-12-23

## Objetivo
A mãe do usuário não gosta de desenho animado. Criar um chip "Sem desenhos", que tira a animação (gênero 16 do TMDB, o mesmo em filmes e séries) do sorteio e das telas de gênero abertas pela aba Buscar.

## Checklist
- [x] RED/GREEN: `TitleFilter` com `noAnimation`, que entra no `isEmpty` e no `_copyWith` (`withNoAnimation`)
- [x] RED/GREEN: `discoverQuery` manda `without_genres=16` com `noAnimation` ligado, em filmes e em séries
- [x] RED/GREEN: chip "Sem desenhos" na `TitleFiltersBar`, sempre à vista, que liga e desliga o filtro (Semantics, 48dp)
- [x] RED/GREEN: na grade do gênero Animação o chip não aparece
- [x] RED/GREEN: no sorteio, com o gênero Animação escolhido, ligar "Sem desenhos" volta o gênero para "Qualquer um" (e o contrário desliga o chip)
- [x] RED/GREEN: o sorteado continua cabendo na tela com todos os filtros (teste da sessão 070)
- [x] RED/GREEN: o chip, o pedido sem animação, a grade da Animação sem chip e o sorteio sem os dois juntos
- [x] Revisão 1: com "Sem desenhos", sem o tema Anime nem os estúdios de desenho; ligar o chip limpa os dois
- [x] Revisão 2: no sorteio, a troca Filmes | Séries leva o "Sem desenhos"
- [x] Revisão 3: o teste dos gêneros do sorteio confere que a folha abriu
- [x] Revisão 6: preferência salva no Perfil vai para o backlog
- [x] REFACTOR, strings no ARB, checagens, emulador e APK

## Decisões
Nenhuma registrada. Escolhas da sessão, combinadas com o usuário: chip em vez de preferência salva (essa foi para o backlog) e a busca por texto de fora, porque quem digita um nome quer achar aquele título.

## Commits
- `ef5b21b` add: chip Sem desenhos nas grades de gênero
- `a4a6767` add: Sem desenhos no sorteio, sem conflito com o gênero Animação
- `e5ab4e9` chore: versão 0.4.3
- `1f98ff6` fix: Sem desenhos segue na troca entre filmes e séries do sorteio
- `7db6605` fix: Sem desenhos tira o tema Anime e os estúdios de desenho
- `6c377c6` docs: log da sessão 071 e backlog
- `20b824e` test: formata testes da sessão 071

## Notas
- **Como funciona:** `without_genres=16` no `/discover`. Um filme misto que o TMDB não marca como Animação continua aparecendo (o Grinch com atores, o Sonic).
- **Conflitos:** o chip some na grade da Animação; no sorteio, com ele ligado, saem da lista o gênero Animação, o tema Anime e os estúdios só de desenho (DreamWorks Animation, Ghibli, Illumination, Pixar; a Disney fica). Ligar o chip limpa o tema e o estúdio de desenho.
- **Troca Filmes | Séries no sorteio:** leva os streamings e o "Sem desenhos" (`TitleFilter.sharedByKinds`).
- **`/revisar`:** só o `code-reviewer` (o diff não toca rede, auth nem config). Os itens 1 a 3 foram corrigidos; o 6 foi para o backlog; os outros não pediram mudança.
- **Checagens do fechamento:** format sem mudança (o primeiro fechamento parou nele: dois testes sem formatar, corrigidos em commit próprio), `pub get --enforce-lockfile` sem mudar o `lib/l10n`, analyze `--fatal-infos` sem issues, 3130 testes, 456 das regras do Firestore, `gitleaks git` limpo. `.maestro/sem-conta.yaml` passou.
- **Pendente:** o usuário conferir a 0.4.3 no celular da mãe; a preferência salva no Perfil está no backlog.
- **Emulador:** `Api34_Phone`. O Pixel 9 e o Medium Phone estão sem espaço (apps de outros projetos, não mexi). No `Api34_Phone` havia uma 0.1.0 debug do app, de outra assinatura: foi desinstalada para a release entrar. Conferido: o chip nas grades (Família sem os desenhos), no sorteio, a troca para Séries com o chip ligado e o tema Anime fora da lista.
- **APK:** 0.4.3 (versionCode 7), SHA-256 `5b249f8cd47329473abc7abe1b6ac31804eba9bc7d3e5137e59c51c9df53c4bb`, fora do repositório.
