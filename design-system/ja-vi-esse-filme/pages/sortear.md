# Override — O que ver hoje?

> Vale para a tela do sorteio, aberta pelo botão flutuante do Descobrir (sessão 058). O que não está aqui segue o `MASTER.md`.

- **Entrada:** botão flutuante com ícone e texto no Descobrir. Com Filmes escolhido, sorteia filmes; com Séries, séries (decisão 026). A grade reserva o espaço do botão no fim da rolagem.
- **Abre já sorteando**, sem perguntar nada antes. As escolhas ficam no alto, na mesma barra da grade de um gênero (`buscar.md`), com o gênero a mais: "Meus streamings", gênero, país e nota à vista, e os outros em "Mais filtros" (sessão 066). Cada troca sorteia de novo. Com algum serviço escolhido, "Trocar serviços" abre a escolha sem sortear; na volta, só sorteia de novo se o filtro estiver ligado e a escolha tiver mudado (sessão 065).
- **Quem entra no sorteio:** nota 7 ou mais no TMDB, a menos que a pessoa troque a nota; "Limpar filtros" volta para 7. São sorteados os 200 mais populares das escolhas. O que tem a marca **Já vi** é pulado. Com uma duração escolhida, a dos Detalhes é conferida antes de mostrar, porque o filtro do TMDB deixa passar filmes mais longos. Não repete até acabar; para quem já viu quase tudo, depois de 20 pulados seguidos aceita o próximo, para não fazer esperar.
- **Sorteado:** pôster de 180dp no centro, título, ano e nota. "Ver detalhes" (principal) e "Sortear outro" ficam num rodapé fixo, para não saírem do lugar a cada sorteio; enquanto sorteia, "Ver detalhes" fica desabilitado. O toque no pôster também abre os Detalhes.
- **Carregando:** skeleton do pôster no mesmo lugar. **Vazio:** "Limpar filtros", ou "Tentar de novo" sem nenhuma escolha. **Erro:** "Tentar de novo".
- O leitor de tela ouve o título a cada sorteio (região viva). O pôster fica fora da semântica, porque o título e o botão dizem o mesmo.
