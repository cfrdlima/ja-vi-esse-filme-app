# 027 — Quais recursos do TMDB entram no app

**Data**: 2026-12-15 · **Status**: aceita

## Contexto
O usuário pediu o app bem completo, com os recursos mais interessantes do TMDB para filmes e séries, e ao mesmo tempo a interface mais simples possível (decisão 026). Hoje o app usa populares, em cartaz, melhor avaliados, busca de filmes e os detalhes com elenco, traduções e vídeos.

Um recurso entra se responde a uma pergunta de quem quer ver um filme: "o que está fazendo sucesso?", "onde eu vejo?", "é para a minha idade?", "o que vejo depois?", "de onde conheço esse ator?".

## Decisão
Entram, com os endpoints da documentação do TMDB:

| Recurso | Filmes | Séries |
|---|---|---|
| Em alta na semana | `/trending/movie/week` | `/trending/tv/week` |
| Em breve nos cinemas | `/movie/upcoming` (BR) | não há |
| Onde assistir | `/movie/{id}/watch/providers` | `/tv/{id}/watch/providers` |
| Classificação indicativa | `/movie/{id}/release_dates` (BR) | `/tv/{id}/content_ratings` (BR) |
| Recomendados | `/movie/{id}/recommendations` | `/tv/{id}/recommendations` |
| A saga completa | `belongs_to_collection` e `/collection/{id}` | não há |
| Temporadas e episódios, só leitura | não há | `seasons` e `/tv/{id}/season/{n}` |
| Página do ator | `/person/{id}` e `/person/{id}/combined_credits` | a mesma |
| Por gênero | `/genre/movie/list` e `/discover/movie` | `/genre/tv/list` e `/discover/tv` |

Para caber numa interface simples:
- **Descobrir:** "Em alta" entra no lugar de "Populares", que responde à mesma pergunta. Filmes: Em alta, Em cartaz, Em breve e Mais bem avaliados. Séries: Em alta, No ar e Mais bem avaliadas.
  **Emenda (sessão 037):** na tela, "Mais bem avaliados" e "Mais bem avaliadas" viraram "Melhores", para os quatro chips caberem numa linha.
- **Detalhes:** "Onde assistir" fica no alto, logo depois das marcas. Uma seção sem dado não aparece.
- **Um "Recomendados" só.** Os Semelhantes (`/similar`, por gênero e palavra-chave) servem de reserva quando ele vem vazio.
- **Gênero sem ordenação** na tela: só a escolha do gênero, por popularidade.
  **Emenda (sessão 048):** a lista de gêneros é fixa no app, traduzida, e não vem de `/genre/*/list`: ela quase não muda, e o TMDB manda parte dos gêneros de TV em inglês. Um gênero novo do TMDB só entra com uma versão nova. Os gêneros ficam no inicial da Buscar. O "Cinema TV" (10770) fica de fora: diz por onde o filme saiu, e não o tipo de história.

- **Emenda (sessão 057):** a Buscar também acha atores e diretores (`/search/person`), com o mesmo termo do campo. A página da pessoa passa a incluir o que ela dirigiu ou criou. Os Detalhes da série dizem quando sai o próximo episódio (`next_episode_to_air`) ou se ela acabou (`status`), sem pedido novo.

- **Emenda (sessão 060):** a grade de um gênero filtra por tema (`with_keywords`), estúdio (`with_companies`) e emissora (`with_networks`), em listas fixas e traduzidas. As palavras-chave e as emissoras de cada título continuam fora dos Detalhes.

- **Emenda (sessão 061):** o inicial da Buscar mostra os atores em alta na semana (`/trending/person/week`).

- **Emenda (sessão 062):** a galeria entra, a pedido do usuário: até dez fotos sem texto nos Detalhes (`images`, no mesmo pedido).

Ficam de fora: avaliações de usuários (texto livre, quase sempre em inglês), palavras-chave, bilheteria e orçamento, emissoras, e tudo da conta do TMDB (decisão 010).

## Consequências
- O que aceita `append_to_response` (até 20 itens) vai no mesmo pedido dos detalhes, para não multiplicar chamadas nem 429.
- Os campos de cada resposta são conferidos na documentação antes do model, na sessão do recurso. Os de "Onde assistir" por título não foram conferidos nesta sessão.
- "Onde assistir" exige a atribuição ao JustWatch.
- Todo recurso tolera dado ausente no Brasil: sem classificação, sem provedor e sem biografia em português são casos comuns, com teste.
- A política de privacidade passa a citar que o TMDB recebe também os atores, as coleções e os gêneros abertos, na versão nova da Fase 5 ou na seguinte, antes do APK que os trouxer.
