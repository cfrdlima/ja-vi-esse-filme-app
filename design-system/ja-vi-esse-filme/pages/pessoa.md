# Override — Página da pessoa

> Vale para a tela aberta ao tocar numa pessoa do elenco (sessão 045, decisão 027) ou achada na Buscar (sessão 057). O que não está aqui segue o `MASTER.md` e o override `detalhes.md`.
> Consulta à `ui-ux-pro-max` na sessão 045: `ux` "Truncation" (texto longo cortado com reticências e opção de expandir), `ux` "Alt Text" e `ux` "Line Length". A busca por página de perfil na stack Flutter não trouxe regra; o layout repete o dos Detalhes e o da grade.

## Estrutura
- `Scaffold` com `AppBar` de voltar e o nome numa linha, com reticências. A barra das abas continua visível.
- Ordem de leitura: foto e nome, biografia, seletor, grade de títulos. Tudo rola junto.

## Cabeçalho
- Foto 2:3 com **120dp** (`AppSizes.detailsPosterWidth`, `h632`, raio `md`) à esquerda e o nome em `headlineSmall` à direita, sem limite de linhas. Leitor de tela: "Foto de <nome>". Sem foto, o placeholder de pessoa do elenco.
- Sem idade, local de nascimento nem redes sociais: a página responde "de onde conheço esse ator?".

## Biografia
- Título de seção "Biografia" e o texto em `bodyLarge`, com até **5** linhas e reticências. "Ler mais" mostra tudo, e "Ler menos" recolhe. Ao contrário da sinopse, ela não é o conteúdo principal, e inteira empurraria os títulos para longe.
- Quando o texto cabe em 5 linhas, não há botão.
- Vem em português. Sem tradução, em inglês, como a sinopse usa o idioma original (decisão 008). Sem nenhuma, a seção some.

## Filmes e séries
- O seletor "Filmes | Séries" das outras telas (decisão 026), começando em Filmes. Com só um dos tipos, o seletor some, e um título de seção ("Filmes" ou "Séries") fica no lugar.
- Grade de pôsteres igual à do Descobrir, com até **30** títulos de cada tipo, os mais conhecidos primeiro (mais votos no TMDB; a popularidade do TMDB premia o que está no ar, e não o que a pessoa lembra).
- O que a pessoa atuou, **dirigiu** (filmes) **ou criou** (séries) (sessão 057), tudo junto: quem procura um diretor quer ver os filmes dele. Produção, roteiro e direção de episódio ficam de fora. Entrevistas, telejornais, imagens de arquivo e aparições como a própria pessoa ficam de fora, e só aparecem quando ela não tem nenhum papel (apresentadores).
- Sem nenhum título: "Nenhum filme ou série para mostrar."

## Navegação
- Tocar num pôster empilha os Detalhes, sem voo do pôster, como em "Recomendados".

## Estados
- **Carregando:** o skeleton dos Detalhes. **Não encontrada:** "Pessoa não encontrada.", sem ação além do voltar. **Erro:** mensagem e "Tentar de novo". **Sucesso:** acima.
