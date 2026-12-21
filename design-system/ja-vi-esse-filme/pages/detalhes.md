# Override — Detalhes do filme

> Vale para a tela de detalhes, aberta pela Descobrir e pela Buscar. O que não está aqui segue o `MASTER.md`. O pôster, o placeholder e o pulso do skeleton são os do override `descobrir.md`.
> Consulta à `ui-ux-pro-max` (stack Flutter) na sessão 011:
> - `ux` "Back Button" e `back-behavior`: o voltar é previsível e preserva a rolagem e o estado da tela anterior;
> - `ux` "Line Length" e "Line Height": texto longo com no máximo 65 a 75 caracteres por linha e entrelinha de 1,5;
> - `ux` "Alt Text": imagem com conteúdo tem texto alternativo;
> - `ux` "Image Optimization": tamanho de imagem adequado ao espaço;
> - `truncation-strategy` e `dynamic-type`: quebrar linha antes de cortar, e crescer com a fonte do sistema;
> - stack Flutter "Use Hero for transitions": adotado na sessão 012 (ver "Transição");
> - stack Flutter "Use ListView.builder": avaliado para o elenco e não usado (ver "Elenco").
> A busca por lista horizontal de imagens na stack Flutter não trouxe resultado. O layout do elenco abaixo é padrão geral (fallback).

## Estrutura
- `Scaffold` com `AppBar` de voltar (seta padrão, com tooltip do Material) e o título do filme numa linha, com reticências. A barra inferior das abas continua visível, porque a tela é uma rota dentro da aba.
- O conteúdo rola inteiro na vertical, com padding `md`, e a largura do texto fica limitada a **640dp** (`AppSizes.readableWidth`), centralizada no tablet.
- Ordem de leitura: cabeçalho, marcas, onde assistir, gêneros, sinopse, elenco, trailers, a saga completa (filme) ou as temporadas (série), recomendados.

## Cabeçalho
- Linha com o pôster à esquerda (**120dp** de largura, 2:3, `w342`, raio `md`) e, à direita, numa coluna que quebra linha:
  - título em `headlineSmall`, sem limite de linhas;
  - data de lançamento no formato curto do pt-BR ("25/05/1977");
  - duração em horas e minutos ("2 h 1 min", ou "45 min" abaixo de uma hora);
  - classificação indicativa do Brasil por extenso ("Livre para todos", "A partir de 12 anos"), com rótulo de leitor de tela "Classificação indicativa: a partir de 12 anos" (sessão 043; ver abaixo);
  - nota com uma casa decimal e vírgula ("8,2"), com ícone de estrela decorativo e rótulo de leitor de tela "Nota 8,2 de 10".
- O que o TMDB não mandar (sem data, duração nula ou 0, nota 0) some, sem traço nem "desconhecido".
- O pôster aqui é imagem com conteúdo: o `Semantics` diz "Pôster de <título>". Sem `poster_path`, mostra o placeholder desenhado.

### Classificação indicativa (sessão 043, decisão 027)
> Consulta à `ui-ux-pro-max` na sessão 043: `ux` "Color Only" (o sentido não depende de cor) e stack Flutter "Use Semantics widget". As buscas não trouxeram regra para selo de idade; a linha de texto é padrão geral (fallback).

- **Onde:** no cabeçalho, depois da data e da duração (ou das temporadas) e antes da nota, no mesmo estilo delas. No filme e na série.
- **Texto, e não o selo colorido oficial:** a frase se entende sem conhecer o código, e o tema não ganha sete cores.
- **Qual vale no filme:** a do cinema. Sem ela, a mais restritiva dos outros lançamentos. A autoclassificação ("A12") aparece como a oficial.
- **Sem classificação do Brasil:** a linha some. A de outro país nunca aparece, porque as faixas são diferentes.

## Onde assistir (sessão 042, decisão 027)
> Consulta à `ui-ux-pro-max` (stack Flutter) na sessão 042: `ux` "Alt Text" (o nome do serviço acompanha o logo, em texto), `ux` "Compact Label Overflow" (o nome não é cortado), stack Flutter "Use Semantics widget" e "Support large fonts". As buscas não trouxeram regra para uma lista de serviços de streaming; o layout abaixo é padrão geral (fallback).

- **Onde:** logo abaixo das marcas, antes dos gêneros. No filme e na série, com os mesmos componentes. Sem nenhum serviço no Brasil, a seção some, com o crédito junto.
- Título de seção "Onde assistir" em `titleMedium`, marcado como cabeçalho.
- **Três grupos**, nesta ordem: "Na assinatura", "De graça" (com ou sem anúncios) e "Alugar ou comprar". Rótulo em `titleSmall` `onSurfaceVariant`; o grupo vazio some. Um serviço aparece uma vez por grupo.
- **Entre grupos:** 16dp (duas vezes `sm`), mais que os 8dp entre as linhas de um grupo, para ver onde cada um acaba.
- **Plano com anúncios:** o TMDB o manda como outro serviço ("Netflix Standard with Ads"). Ele some quando o serviço principal está no mesmo grupo, e fica quando é a única forma de ver ali. Os canais ("HBO Max Amazon Channel") ficam, porque são outra assinatura.
- **Cada serviço:** o logo quadrado de **32dp** (`AppSizes.providerLogo`, `w92`, raio `sm`) e o nome em `bodyMedium`, sem limite de linhas. Um `Wrap` com espaçamento `md` quebra a linha. Sem logo, um quadro com o ícone `live_tv`.
- **Só informativo:** nada é tocável. O TMDB não dá o link do serviço, só o de uma página dele.
- **Leitor de tela:** um nó por grupo, "Na assinatura: Netflix, Max". Logos e textos ficam fora da árvore de semântica.
- **Crédito obrigatório:** "Fonte: JustWatch" em `bodySmall` `onSurfaceVariant`, no fim da seção. A tela Sobre repete o crédito.
- **Fonte grande:** o logo não cresce, porque é marca, e o nome quebra linha ao lado dele.

## Gêneros
- Texto corrido, separado por vírgulas ("Ficção científica, Aventura"), em `bodyLarge` `onSurfaceVariant`. Eram `Chip` sem ação até a sessão 050: com borda, pareciam os botões das marcas logo acima e não faziam nada ao toque. Sem gêneros, a seção some.

## Sinopse
- Título de seção "Sinopse" em `titleMedium`, marcado como cabeçalho para o leitor de tela, e o texto em `bodyLarge` com entrelinha 1,5, sem limite de linhas (o texto é o conteúdo principal; cortar e pedir "ler mais" esconderia sem ganho).
- Sinopse pt-BR vazia usa a do idioma original (decisão 008). Sem nenhuma, mostra "Sinopse não disponível." em `onSurfaceVariant`.

## Elenco
- Título de seção "Elenco" e uma fileira horizontal com até **15** pessoas, na ordem do TMDB (`order`).
- Cada pessoa: foto 2:3 com **96dp** de largura na fonte padrão, crescendo na mesma escala da fonte do sistema para o nome não quebrar no meio da palavra (`w185`, raio `md`, placeholder de pessoa sem `profile_path`), o nome em `bodyMedium` com até 2 linhas e o personagem em `bodySmall` `onSurfaceVariant` numa linha só, ambos com reticências. O cartão mais alto dita a altura da fileira, e um personagem em 2 linhas abria um vão embaixo de todos os outros cartões (sessão 064). O leitor de tela lê "<nome>, <personagem>" num nó só, e a foto é decorativa dentro dele.
- A fileira é uma `Row` dentro de um `SingleChildScrollView` horizontal, e não um `ListView.builder`: são no máximo 15 itens, e assim a altura acompanha a fonte grande sem altura fixa. A última pessoa visível fica cortada na borda, o que mostra que a fileira rola.
- Sem elenco, a seção some.

## Trailers
> Consulta à `ui-ux-pro-max` (stack Flutter) na sessão 013: `ux` "Auto-Play Video" (tocar para assistir, nunca tocar sozinho), `touch-target-size` (≥ 48dp) e `press-feedback` (ripple), `icons` "arrow-square-out" (indicador de link externo: decorativo ao lado de texto visível, e o controle tem nome acessível) e stack Flutter "Use keys for stateful items". A busca por link externo na stack Flutter não trouxe resultado; o resto desta seção é padrão geral (fallback).

- Título de seção "Trailers" (cabeçalho para o leitor de tela) e uma lista vertical com até **3** vídeos (eram 5 até a sessão 050: opções demais, quase iguais), depois do elenco. A ordem vem do domínio: oficiais primeiro, depois português antes dos outros idiomas, depois Brasil antes de Portugal, e por último trailer antes de teaser. Vídeos com a mesma `key` aparecem uma vez só.
- Cada vídeo é um `ListTile` com o ícone de play à esquerda, o nome em `bodyLarge` com até 2 linhas e reticências, o tipo e o site em `bodySmall` `onSurfaceVariant` ("Trailer · YouTube") e o ícone de link externo (`open_in_new`) à direita. O item tem `ValueKey` da `key` do vídeo e o ripple do Material, e a altura mínima é de 48dp, crescendo com a fonte.
- Os ícones são decorativos. O leitor de tela lê o item como link: "<nome>, <tipo>. Abre no YouTube".
- **Sem miniatura:** a imagem viria do `img.youtube.com`, um host a mais para validar e declarar na política. Fica para depois, se fizer falta.
- Tocar abre o YouTube fora do app (decisão 009). Se nenhum app abrir o link, aparece um `SnackBar` com "Não foi possível abrir o trailer.".
- Sem trailer, a seção some.

## Fotos (sessão 062)
- Depois dos trailers, com o título "Fotos": uma faixa de até **10** fotos 16:9 de 220dp, sempre com uma cortada na borda. Só imagens sem texto, as mais votadas primeiro. Sem foto, a seção some.
- A faixa é preguiçosa para o lado: ao abrir os Detalhes, baixa só as primeiras fotos, e as outras conforme ela anda.
- O toque abre a foto em tela cheia, sobre a barra das abas. Passa arrastando ou pelos botões "Foto anterior" e "Próxima foto"; o título diz "Foto 2 de 10". Sem zoom: o gesto brigaria com o de passar a foto.

## A saga completa (sessão 046, decisão 027)
> Consulta à `ui-ux-pro-max` na sessão 046: `ux` sobre indicar o item atual (a indicação é em texto, e não só em cor) e stack Flutter sobre estados de carregamento. Não há regra para fileira de coleção; o layout repete o dos recomendados.

- **Onde:** só no filme, depois dos trailers e antes dos recomendados. O filme sem coleção, ou sozinho na dele, não tem a seção.
- Título de seção "A saga completa" e uma fileira horizontal com **todos** os filmes da coleção, na ordem de lançamento; os ainda sem data ficam no fim.
- **Cada filme:** o cartão dos recomendados (132dp, nome em até 2 linhas), com o ano em `bodySmall` `onSurfaceVariant`. Sem data, "Sem data".
- **O filme aberto** aparece na ordem, com "Este filme" no lugar do ano, e não é tocável. A fileira já começa no filme anterior a ele, para ele aparecer sem rolar numa saga longa.
- Vem num pedido à parte (`/collection/{id}`), para uma falha nele não derrubar os Detalhes. **Carregando:** três blocos de pôster no pulso. **Erro:** mensagem curta e "Tentar de novo" na própria seção. **Coleção que o TMDB não tem mais:** a seção some.

## Temporadas (sessão 047, decisão 027)
- **Onde:** só na série, no lugar em que o filme tem a saga, com a mesma fileira e o mesmo cartão. Sem temporada com episódios, a seção some.
- **Cada temporada:** o pôster dela, o nome ("Temporada 1") e o número de episódios. Na ordem em que se assiste, com os Especiais (temporada 0 do TMDB) no fim.
- Tocar abre a lista de episódios (override `temporada.md`).

## Recomendados (sessão 044, decisão 027)
> Consulta à `ui-ux-pro-max` na sessão 044: `ux` "Touch Target Size" (≥ 48dp), `ux` "Truncation" (reticências no texto longo) e stack Flutter "Use Semantics widget" e "Use keys for stateful items". As buscas por fileira horizontal só trouxeram regras de web; o layout abaixo repete o do elenco.

- **Onde:** a última seção, depois dos trailers, porque responde "o que vejo depois?". No filme, só filmes; na série, só séries.
- Título de seção "Recomendados", também quando a lista é a reserva (os Semelhantes do TMDB): para quem usa, é a mesma coisa.
- **Fileira horizontal** com até **15** títulos, na ordem do TMDB, sem o título aberto e sem repetidos. É uma `Row` como a do elenco, pelo mesmo motivo.
- **Cada título:** pôster 2:3 com **132dp** de largura na fonte padrão (`AppSizes.recommendedPosterWidth`, `w342`; com 120dp cabiam três exatos em 411dp, e nada mostrava que a fileira rola), crescendo com a fonte do sistema como a foto do elenco, e o nome abaixo em `bodyMedium`, com até 2 linhas e reticências. O nome aparece porque nem todo mundo reconhece o filme pela capa.
- **Toque:** o cartão inteiro, pôster e nome, é um botão só, com o ripple por cima. O leitor de tela lê o nome completo uma vez.
- Sem recomendados nem semelhantes, a seção some.

### Navegação
- Tocar empilha os Detalhes do título na mesma aba. O voltar devolve o título anterior, na mesma rolagem, até chegar à tela de onde a pessoa saiu. Tocar na aba já aberta volta direto para a raiz dela.
- **Sem voo do pôster:** a transição é só a da rota. Duas telas de Detalhes podem ter vários títulos em comum nas fileiras, e todos voariam ao mesmo tempo no voltar (`ux` "Excessive Motion": um único elemento animado). O pôster ainda aparece no primeiro quadro, pelo `extra`.

## Estados
- **Carregando:** skeleton com o bloco do pôster, três linhas de texto do cabeçalho e um bloco de parágrafo, no pulso da Descobrir (parado com "reduzir movimento"). `Semantics` de "carregando". O título da `AppBar` fica vazio até o filme chegar.
- **Não encontrado (404 ou id inválido na rota):** a mensagem centralizada da grade (`StateMessage`), "Filme não encontrado.", e nenhuma ação além do voltar da `AppBar`. Repetir daria o mesmo resultado.
- **Erro:** mensagem por tipo de falha e o `RetryButton` com a espera do 429, como na grade.
- **Sucesso:** conteúdo acima.
- A mensagem do não encontrado e do erro é região viva (`liveRegion`), como na grade.

## Navegação e transição
- Tocar num pôster da grade abre os detalhes na mesma aba (`/descobrir/filme/:id` ou `/buscar/filme/:id`). O pôster da grade tem `Semantics` de botão e alvo do tamanho da célula (sempre ≥ 48dp).
- O voltar (seta, gesto ou botão do sistema) desempilha só os detalhes e devolve a grade na mesma rolagem, com a busca ou a categoria intactas.
- **Transição:** a padrão do Material para rota empilhada, com o pôster voando da grade até o cabeçalho num `Hero(tag: 'poster-<id>')` (sessão 012; consulta à `ui-ux-pro-max`: stack Flutter "Use Hero for transitions", `ux` "Excessive Motion", com um único elemento animado, e "Reduced Motion").
  - **Tag única:** a tag só precisa ser única dentro de um navigator. Cada aba tem o seu (o go_router 18.1.0 dá um `HeroController` do Material a cada um), a grade tira os ids repetidos que o TMDB manda entre as páginas e a Descobrir só monta a grade de uma categoria por vez.
  - **Destino no primeiro quadro:** os detalhes carregam depois do push, e sem destino o `Hero` não voa. A grade passa o `Movie` à rota (`extra`), e o skeleton mostra o pôster de verdade no lugar do bloco pulsante. Sem `extra` (URL direta), fica o skeleton de sempre, sem voo.
  - **Erro e "não encontrado"** não têm pôster, então o voltar desses estados usa só a transição da rota.
  - **Movimento reduzido:** com `disableAnimations`, não há `Hero` e a troca é a da rota.
  - **Mesma imagem no cache:** o pôster é decodificado no tamanho do arquivo (`w342`), sem `memCacheWidth` por largura. Assim a grade, o voo e o cabeçalho usam a mesma imagem já decodificada, e o pôster voa desenhado, sem passar pelo placeholder.
  - **Teclado:** o shell não encolhe com o teclado (cada tela desvia sozinha, e a aba recebe só a parte do teclado acima da barra). Se o navigator da aba mudasse de tamanho com o teclado fechando no meio do voo, o pôster sairia esticado.

## Marcas (sessão 022)
> Consulta à `ui-ux-pro-max` (stack Flutter) na sessão 022: `ux` "Color Only" (o estado não é só cor), `state-clarity` e "Contextual Semantics" (o controle anuncia se está selecionado), `touch-target-size` (≥ 48dp), `ux` "Content Jumping" (os estados assíncronos ocupam um espaço estável), `modal-escape` e `modal-motion` (a folha fecha com o gesto e com um botão, e sobe da borda de baixo). As buscas por "bottom sheet" e "modal sheet" na stack Flutter não trouxeram resultado; a folha abaixo segue o `MASTER.md` (diálogo / bottom sheet) e é padrão geral (fallback).

- **Onde:** logo abaixo do cabeçalho, antes dos gêneros. Só aparece com o filme carregado e com título: sem título, não há cópia válida para a Estante (decisão 013), e a fileira some.
- **Três marcas**, nesta ordem: **Já vi** (`check_circle_outline` → `check_circle`), **Quero ver** (`bookmark_border` → `bookmark`) e **Favorito** (`favorite_border` → `favorite`). Cada uma é um `FilterChip` com ícone e texto, sem o "check" do chip: o ícone troca de contorno para cheio, e o fundo usa o `secondaryContainer` do chip selecionado. O estado nunca é só a cor.
- **Layout:** `Wrap` com espaçamento `sm`, que quebra linha com fonte grande. Alvo de toque ≥ 48dp (`MaterialTapTargetSize.padded`).
- **Leitor de tela:** cada chip é um botão de alternar com o nome da marca e "selecionado" quando ligado (o `FilterChip` já expõe o `selected`). O ícone é decorativo.
- **Toque:** liga ou desliga na hora (otimista). Não há indicador de "salvando": offline, a confirmação pode levar horas, e a marca já vale no aparelho.
- **Desmarcar logo depois de marcar** é ignorado até a Estante mostrar a marca, porque o desmarcar precisa do documento lido. O Firestore confirma no aparelho em milissegundos, mesmo offline, então na prática o segundo toque já encontra a marca (`/revisar` da sessão 022).
- **Recusa do servidor:** o Firestore primeiro confirma a marca no aparelho e só depois o servidor responde. Uma recusa que chega depois da confirmação local também mostra a mensagem com "tentar de novo".

### Estados das marcas
- **Carregando:** três blocos no formato dos chips, no pulso do skeleton, com `Semantics` "Carregando suas marcas". Ocupam o mesmo espaço dos chips, para a tela não pular.
- **Deslogado:** os três chips desligados. Tocar abre a folha de login; depois do login, a marca tocada entra sozinha.
- **Erro de leitura:** "Não deu para carregar o que você marcou." em `bodyMedium` e o `RetryButton.text` ao lado, como região viva.
- **Escrita recusada:** os chips voltam ao que a Estante diz, e abaixo deles aparece a mensagem da falha em `bodyMedium` com o `RetryButton.text`, como região viva. Mexer de novo numa marca tira a mensagem.

### Nota e dia em que assistiu (sessão 028, decisão 018)
> Consulta à `ui-ux-pro-max` (stack Flutter) na sessão 028: `ux` "Input Labels" (rótulo visível, não só ícone), "Dragging Movements" (alternativa de um toque, sem arrastar), "Confirmation Dialogs" (confirmar antes de apagar), "Date Formatting" (data no formato do pt-BR) e stack Flutter "Use Semantics widget" e "Support large fonts". As buscas por "rating stars" e por seletor de data não trouxeram regra específica; o controle de estrelas abaixo é padrão geral (fallback).

- **Onde:** logo abaixo dos chips das marcas, só com o **Assistido** ligado na tela **e** já confirmado pela Estante: sem o documento lido, não há onde gravar (o Firestore confirma no aparelho em milissegundos, mesmo offline). Desligar o Assistido some com o bloco.
- **Nota:** rótulo "Sua nota" em `titleSmall` e uma fileira de **5 estrelas** (`star_border`, `star_half`, `star`), cada uma um `IconButton` com alvo de 48dp, na cor `primary` quando cheia ou meia, e `onSurfaceVariant` vazia. O estado vem da forma do ícone, e não só da cor.
  - **Toque:** na estrela *n*, a nota vira *n* estrelas; tocar de novo na mesma estrela com *n* cheias dá *n* − 0,5. Não há arrastar nem meio alvo de 24dp.
  - **Valor escrito** ao lado das estrelas ("4,5 de 5 estrelas"), porque o segundo toque tira meia estrela sem outro aviso (sessão 050).
  - **Tirar a nota:** `TextButton` "Tirar nota" ao lado das estrelas, só com nota.
  - **Leitor de tela:** a fileira é um nó só, com o papel de controle deslizante (`slider`), o rótulo "Sua nota" e o valor "3,5 de 5 estrelas" (ou "Sem nota"). Deslizar para cima ou para baixo muda meia estrela (`onIncrease` / `onDecrease`), sem a ação de subir com 5 estrelas nem a de descer sem nota; as estrelas e o título "Sua nota" ficam fora da árvore de semântica (o nó já leva o rótulo).
  - **Fonte grande:** a fileira cabe em 5 × 48dp = 240dp; o valor e o "Tirar nota" quebram para a linha de baixo (`Wrap`).
- **Dia:** rótulo "Quando assistiu" em `titleSmall` e um `TextButton.icon` (`event`) com a data no formato curto do pt-BR.
  - **Escolhido:** "10/11/2026", com o `TextButton` "Tirar dia" ao lado.
  - **Sem dia escolhido:** a sugestão "10/11/2026 (dia em que marcou)" em `onSurfaceVariant`, que não é gravada (decisão 018).
  - **Seletor:** `showDatePicker` do Material com o dia escolhido ou o sugerido aberto, de 1º/1/1888 até hoje (relógio do aparelho na hora de abrir). Cancelar não grava nada. O botão tem a dica "Escolher quando assistiu" para o leitor de tela.
- **Otimista**, como as marcas: a nota e o dia aparecem na hora e ficam na tela até a escrita terminar; só a recusa do servidor volta o valor, com a mensagem da falha e o `RetryButton.text` abaixo do bloco, como região viva.
- **Desmarcar o Assistido com nota, comentário ou dia:** antes, um `AlertDialog` "Tirar de “Já vi”?" com "Sua nota, seu comentário e o dia em que assistiu também serão apagados." e as ações "Cancelar" e "Tirar". Sem nada disso, desmarca na hora, como antes. Se outro aparelho tirar o Assistido com o diálogo aberto, o "Tirar" não faz nada.

### Comentário (sessões 067 e 069, decisão 029)
> Consulta à `ui-ux-pro-max` na sessão 069: sem regra específica para um cartão de texto do próprio usuário; o cartão abaixo é padrão geral (fallback).
- **Onde:** logo abaixo das estrelas e acima do dia, nas mesmas condições da nota.
- **Sem comentário:** `OutlinedButton.icon` (`edit_outlined`) "Escrever comentário".
- **Com comentário:** um cartão `surfaceContainerHigh` na largura toda, com o título "Meu comentário" em `titleSmall` e o lápis, os dois em `primary`, e o texto inteiro em `bodyLarge`. O cartão todo é o alvo, e um nó só para o leitor de tela, com a dica "Editar comentário". O texto pequeno num botão passava despercebido no uso real. Não corta com reticências: são no máximo 200 caracteres.
- **Diálogo:** um campo que cresce com o texto, o contador "12 de 200" e "Não aparece para outras pessoas no app.". Ações "Apagar" (só ao editar), "Cancelar" e "Salvar". O Enter salva. O toque fora não fecha, para não perder o texto. Longo demais, diz o limite e desabilita o "Salvar"; quebras de linha coladas viram espaço.
- **Otimista**, como a nota, com a mesma mensagem de recusa. O texto recusado volta ao campo quando a pessoa abre o diálogo de novo, até ela gravar outro, apagá-lo ou sair dos Detalhes.
- **Se outro aparelho tirar o Assistido com o diálogo aberto**, o "Salvar" não grava nada, como no "Tirar".

### Adicionar à lista (sessão 029, decisão 019)
> Consulta à `ui-ux-pro-max` na sessão 029: ver a seção "Aba Listas" do `estante.md`. A folha com caixas de seleção é padrão geral (fallback).

- **Onde:** um `OutlinedButton.icon` logo abaixo dos chips das marcas (e do bloco da nota, se ele aparecer): `playlist_add` com "Adicionar à lista" quando o filme não está em nenhuma, e `playlist_add_check` com "Nas suas listas" quando está. Sem a contagem: o filme pode guardar a chave de uma lista apagada em outro aparelho, que contaria a mais. Alvo de 48dp.
- **Sem conta:** o toque abre a folha de login, como as marcas. Depois de entrar, abre a folha das listas.
- **Folha:** `showModalBottomSheet` com o mesmo visual da folha de login. Título "Adicionar à lista" em `titleLarge`, com o `CloseButton` ao lado, e um `CheckboxListTile` por lista, em ordem alfabética, com o nome em até duas linhas. A folha fica na altura padrão do Material e rola por dentro, e o "Nova lista" fica no fim.
  - **Marcar e desmarcar são otimistas:** a caixa muda na hora. Se o servidor recusar, a caixa volta, e a mensagem da falha aparece abaixo da lista com o `RetryButton.text`, como região viva.
  - **Lista cheia (200 filmes):** o app só conta os filmes da lista no toque (contar todas ao abrir custaria uma leitura por lista). A caixa marca, volta, e a mensagem "Esta lista chegou ao limite de 200 filmes." aparece abaixo das caixas.
  - **Nova lista:** um `ListTile` com o ícone `add` abre o diálogo do nome do `estante.md`. Criar a lista também põe o filme nela, e a caixa nova já aparece marcada.
  - **Sem listas:** "Você ainda não tem listas." no lugar das caixas, com o "Nova lista" logo abaixo.
  - **Carregando:** um skeleton de três linhas. **Erro:** a mensagem e "Tentar de novo".
- **Fechar a folha** com o gesto para baixo, com o toque fora ou com o `CloseButton` não desfaz nada: cada caixa já gravou.

### Folha de login
- `showModalBottomSheet` com fundo `surfaceContainerHigh`, raio `lg` só nos cantos de cima, scrim a 50% e alça de arrastar. Fecha com o gesto para baixo, com o toque fora e com o `CloseButton` no canto (tooltip do Material).
- Conteúdo, com padding `lg`: título "Entre para guardar seus filmes e séries" em `titleLarge`; texto "Com a conta Google, o que você marcar fica guardado e aparece em qualquer aparelho." em `bodyMedium` `onSurfaceVariant`; e o botão "Entrar com o Google" do Perfil (override `perfil.md`), com o mesmo estado de "entrando".
- **Falha no login:** a mensagem da falha acima do botão, como região viva, e o botão volta a ser "tentar de novo".
- **Sucesso:** a folha fecha sozinha e a marca entra. **Cancelar o seletor do Google** deixa a folha aberta, sem erro.

## Série (sessão 038)
> Consulta à `ui-ux-pro-max` na sessão 038: `ux` "Back Button" (o voltar preserva a tela anterior) e "Loading Indicators" (skeleton estável, com o estado ocupado anunciado). As buscas por hierarquia e por metadados de uma tela de detalhes na stack Flutter não trouxeram resultado.

A tela da série é a mesma do filme, com os mesmos componentes (`core/details/`), para quem usa não precisar aprender outra. O que muda:

- **Cabeçalho:** nome, data de estreia no formato curto, número de temporadas ("1 temporada", "8 temporadas") no lugar da duração, e a nota. Temporadas nulas ou 0 somem.
- **Elenco:** cada pessoa aparece uma vez. Quem fez mais de um papel mostra o personagem com mais episódios. O TMDB não conta a temporada mais nova nesse elenco; se a lista vier vazia, a seção some.
- **Marcas, nota e dia:** iguais aos do filme, para a série inteira, gravados na Estante das séries (sessão 041). Não há "Adicionar à lista": as listas são só de filmes (decisão 026).
- **Placeholder do pôster:** o ícone de TV da grade.
- **Próximo episódio (sessão 057):** a última linha de texto do cabeçalho. Com episódio marcado: "Próximo episódio: 10/01/2027 (temporada 3, episódio 4)". Sem ele, a situação: "Próximo episódio ainda sem data", "Série encerrada" ou "Série cancelada". Nas outras situações do TMDB, nada.
- **Não encontrada:** "Série não encontrada."
- **Navegação:** `/descobrir/serie/:id`. O pôster voa com `Hero(tag: 'series-poster-<id>')`, porque um filme e uma série podem ter o mesmo id.
