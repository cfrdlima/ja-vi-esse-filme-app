# 026 — Séries separadas dos filmes

**Data**: 2026-12-15 · **Status**: aceita

## Contexto
O app vai ganhar séries. O usuário pediu filmes e séries **separados**, no Descobrir e na Estante, e a interface mais simples possível, para quem tem pouca prática com o celular.

Pontos que pesaram:
- No TMDB, filme e série têm numerações próprias: o mesmo id pode ser um filme e uma série.
- Os campos mudam de nome (conferido na documentação do TMDB em 2026-12-15): `name`, `original_name` e `first_air_date` no lugar de `title`, `original_title` e `release_date`. `/tv/{id}` traz `number_of_seasons`, `number_of_episodes` e `episode_run_time`, que é uma lista.
- A Estante já tem quatro abas (Assistidos, Quero assistir, Favoritos e Listas), que rolam para o lado.

## Opções consideradas
Sobre a tela:
1. **Um seletor "Filmes | Séries" no topo** do Descobrir, da Buscar e da Estante, sempre no mesmo lugar.
2. **Abas próprias na barra de baixo.** A barra passaria de quatro para cinco ou mais itens, e a Estante ainda precisaria de separação.
3. **Tudo junto, com um selo "Série".** Recusada pelo usuário.

Sobre o Firestore:
1. **Coleção própria, `users/{uid}/series/{seriesId}`.** Cada tela consulta uma coleção só, com a ordem, o limite e o teto da decisão 014.
2. **A coleção `movies` com id `tv-<id>`.** Só compensaria com filmes e séries na mesma grade. Separados, pediria filtro por tipo e índice composto.

Sobre a marcação:
1. **A série inteira.**
2. **Por temporada ou episódio.** Mais telas, mais toques e muito mais dados.

## Decisão
Opção 1 nas três.

- **Seletor:** dois botões lado a lado, na largura da tela, com texto e ícone, no topo das três telas. Cada tela começa em Filmes e guarda a própria escolha enquanto o app está aberto.
- **Descobrir séries:** Em alta (`/trending/tv/week`, [decisão 027](027-recursos-do-tmdb.md)), No ar (`/tv/on_the_air`) e Mais bem avaliadas (`/tv/top_rated`). A busca usa `/search/tv` com `include_adult=false`.
- **Estante:** as mesmas marcas (assistida, quero assistir, favorita), nota e dia em que assistiu, para a série inteira.
- **Listas personalizadas ficam só com filmes** por enquanto. Misturar os dois numa lista pediria juntar duas consultas, e separar dentro da lista seria mais um seletor. Séries em listas ficam no BACKLOG.
- **Documento da série:** o formato do filme (decisões 013 e 018) sem o campo `lists`: `title` recebe o `name` do TMDB, e `posterPath`, `cachedAt`, as marcas, `rating` e `watchedOn` seguem as mesmas regras.
- **Código:** feature `lib/features/series` para o que vem do TMDB. A Estante das séries fica em `lib/features/shelf`. O que filmes e séries usarem igual vai para `core/` quando o segundo uso aparecer, e não antes.

Esta decisão complementa a 013, a 014 e a 018.

## Consequências
- Os filmes já marcados não mudam, e não há migração.
- No mesmo ciclo de TDD da Estante das séries: as regras e os testes da coleção `series`, o `UserCollections.all` (exclusão da conta) e a limpeza mensal (decisão 017), que passa a consultar `/tv/{id}`. Sem isso, sobraria dado depois da exclusão.
- A política de privacidade e a página de exclusão citam as séries antes de um APK com a Estante das séries chegar à família.
- As telas com o seletor passam pela `ui-ux-pro-max`, e a Estante não pode ficar com duas fileiras difíceis de entender: o desenho das abas é revisto na sessão dela.
