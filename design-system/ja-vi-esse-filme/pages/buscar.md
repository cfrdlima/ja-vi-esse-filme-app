# Override — Buscar

> Vale para a aba Buscar. O que não está aqui segue o `MASTER.md` e, para a grade, a paginação e a espera do 429, o override `descobrir.md`.
> Consulta à `ui-ux-pro-max` (stack Flutter) na sessão 010:
> - `ux` "Input Labels": todo campo tem rótulo visível, e a dica (placeholder) não serve de rótulo sozinha;
> - `ux` "No Results" e "Empty States": sem resultado não é tela em branco nem "0 resultados"; mostra mensagem com sugestão do que fazer;
> - `ux` "Autocomplete": resultados aparecem enquanto o usuário digita, com o pedido em debounce, sem exigir "enter";
> - stack Flutter "Use TextEditingController" e "Dispose controllers": o campo tem um controller, descartado no `dispose`;
> - stack Flutter "Use SliverList for custom scroll": a grade e o rodapé ficam num `CustomScrollView` só, sem lista aninhada. O seletor e o campo ficam fora da rolagem da grade.
> A busca "search field clear button" na stack Flutter não trouxe resultado. O botão de limpar e o teclado abaixo são padrão geral (fallback).
>
> Consulta na sessão 039 (seletor "Filmes | Séries" com o campo): o `ux` repetiu "No Results" e "Autocomplete", e a stack Flutter não trouxe nada para `SegmentedButton`, foco e teclado (busca sem resultado). O seletor segue o override `descobrir.md`, e o resto abaixo é padrão geral (fallback).

## Seletor "Filmes | Séries" (decisão 026)
- O `MediaKindSelector` do Descobrir, no topo, **acima** do campo. Começa em Filmes, e a aba guarda a escolha enquanto o app está aberto.
- O campo é um só: trocar o seletor mantém o texto e o foco e busca o mesmo termo do outro lado na hora, sem o debounce. Sem termo válido, só o rótulo do campo muda.
- Só o lado escolhido tem resultados guardados. Voltar ao outro busca de novo.
- O seletor e o campo ocupam no máximo 2/3 da altura. Num celular pequeno com a fonte grande e o teclado aberto, eles rolam nesse espaço, com o campo em foco à vista.

## Campo de busca
- Logo abaixo do seletor, fora da rolagem da grade, com padding `md` nas laterais. É um `TextField` do tema (Material 3), com o rótulo visível "Filme, ator ou diretor" ou "Série, ator ou diretor", conforme o seletor (o título da tela já diz "Buscar") e o ícone de lupa decorativo à esquerda.
- O texto tem no máximo 100 code points, sem contador visível. O campo corta na mesma unidade do domínio (`SearchQuery`), com um `TextInputFormatter`, e não com o `maxLength`, que contaria caracteres visíveis. O aviso de "longo demais" fica como defesa do estado.
- O campo pede ao teclado que não aprenda o termo (`enableIMEPersonalizedLearning: false`). Sugestão e correção continuam ligadas, porque ajudam a digitar títulos.
- A ação do teclado é "buscar" (`TextInputAction.search`). Ela fecha o teclado e busca na hora, sem esperar o debounce.
- Quando há texto, aparece à direita um botão de limpar (`IconButton`, alvo ≥ 48dp, tooltip e rótulo de leitor de tela "Limpar busca"). Ele apaga o termo, volta ao estado inicial e põe o foco no campo (abrindo o teclado, se a rolagem o tinha fechado).
- Arrastar a grade fecha o teclado (`keyboardDismissBehavior: onDrag`).
- A aba guarda o termo e os resultados ao trocar de aba (shell vivo), mas o app não guarda histórico de busca no aparelho (política de privacidade, seção 3).

## Pessoas (sessão 057)
- Acima dos títulos, e rolando com eles, a seção "Pessoas": uma faixa de `ActionChip` com a foto e o nome, que rola para o lado. O toque abre a página da pessoa. Sem ninguém, a faixa some.
- Usa o mesmo campo: não há aba nem seletor novo. Trocar entre Filmes e Séries mantém as mesmas pessoas, sem pedir de novo.
- Só entra quem tem foto e algum trabalho conhecido no TMDB, para o nome de um filme não encher a faixa de homônimos.
- As pessoas chegam **junto** dos títulos, que as esperam por até 3 s: uma faixa atrasada empurraria a grade debaixo do dedo. Se falharem, os títulos aparecem sem a faixa; sem títulos também, a tela mostra o erro com "Tentar de novo", e não um vazio falso.
- Com pessoas e sem títulos: "Nenhum título com esse nome. Toque numa pessoa acima para ver os trabalhos dela."

## Debounce e validação
- O pedido sai **400 ms** depois da última tecla. Cada tecla nova reinicia a contagem.
- O termo é aparado (trim). Com menos de **2** caracteres, nada é pedido e a tela fica no estado inicial.
- Um termo igual ao já mostrado não pede de novo.
- A resposta de um termo antigo que chega depois da do termo novo é descartada.

## Estados
- **Inicial (sem termo ou termo curto):** o texto curto convidando a buscar ("Busque pelo título, em português ou no original, ou pelo nome de um ator ou diretor.") e, abaixo, os gêneros (ver "Gêneros"). Não é erro nem vazio.
- **Carregando:** a mesma grade de skeleton da Descobrir, abaixo do campo, que continua editável. Um termo novo abre uma grade nova, que começa do topo (sem `PageStorageKey`).
- **Vazio:** "Nenhum filme encontrado para “<termo>”. Confira a grafia ou tente o título original." Não tem "Tentar de novo", porque repetir a mesma busca daria o mesmo resultado; a ação é editar o termo.
  - Com Séries escolhido: "Nenhuma série encontrada para “<termo>”…", com a mesma sugestão.
- **Esperando o limite do TMDB:** se, durante a espera de um 429, a pessoa troca o seletor (e a lista do outro lado sai da tela) ou apaga e digita de novo, aparece "Muitos pedidos em pouco tempo. A busca continua sozinha daqui a pouco." Não tem botão, porque a busca abre sozinha no fim da espera.
- **Longo demais:** "Use até 100 caracteres na busca.", sem pedido ao TMDB. O campo já corta no limite, então o aviso só aparece se o estado receber um termo maior por outro caminho.
- **Erro:** mensagem por tipo de falha e o `RetryButton` com a espera do 429, como na Descobrir. Tentar de novo repete o termo atual.
  - Durante a espera de um 429 (teto de 60 s), um termo novo não é pedido: a tela continua no erro com a contagem (ou mostra a espera acima, se o erro já saiu da tela), e o último termo digitado é buscado quando a espera acaba. Apagar ou limpar o campo descarta esse termo.
- **Anúncio:** a mensagem do vazio, do erro, da espera e do "longo demais" é região viva (`liveRegion`), porque o foco fica no campo e o leitor de tela não leria a mudança sozinho.
- **Sucesso:** a grade de pôsteres da Descobrir, de filmes ou de séries, com paginação infinita. O toque abre os Detalhes dentro da aba Buscar.

## Gêneros (sessão 048, decisão 027)
> Consulta à `ui-ux-pro-max` na sessão 048: `ux` "Touch Target Size" (48dp). A stack Flutter não trouxe nada para chips; vale o "Chip Collection Reflow" do override `descobrir.md`.

- **Onde:** no inicial da Buscar, no lugar da lupa grande, e não no Descobrir, que já tem o seletor e os quatro chips. Quem não sabe o que digitar encontra o que tocar.
- Título de seção "Ou escolha um gênero" e um `Wrap` de `ActionChip`, com alvo de 48dp, em ordem alfabética. Os gêneros são os do seletor "Filmes | Séries".
- Nomes curtos ("Ficção e fantasia", "Entrevistas"), os mesmos dos Detalhes da série: o chip corta o rótulo que não cabe, e todos cabem em 320dp com a fonte 2x.
- **Lista fixa no app:** os gêneros do TMDB quase não mudam, e em séries vários vêm em inglês. Assim não há carregamento nem erro nessa tela.
- **A grade do gênero** é uma tela empilhada na aba, com o nome do gênero na `AppBar` e a grade, a paginação e os quatro estados do Descobrir. Sem ordenação na tela: os mais populares primeiro.

## Atores em alta (sessão 061)
- Última faixa do inicial, abaixo dos gêneros, igual em Filmes e Séries: chega depois deles e não empurra nada. Até dez atores da semana no TMDB, só os de nome no nosso alfabeto (um nome em hangul não diz nada à família), com os mesmos chips de "Pessoas"; o toque abre a página da pessoa.
- É um extra: enquanto carrega ou se falhar, não aparece nada. Voltar ao inicial tenta de novo.

## Filtros da grade (sessão 054, Fase 8)
- **Onde:** no alto da grade de um gênero, rolando junto com ela, em todos os estados. A busca por nome não tem filtros, porque o TMDB não os aceita nela.
- **"Todos os gêneros"** é o primeiro chip da lista de gêneros, e abre a mesma grade sem gênero.
- Cada filtro é um `FilterChip` com a seta de lista. Sem escolha, mostra o nome ("País", "Nota"); com escolha, mostra o valor ("Brasil", "Nota 7 ou mais") e fica marcado.
- O toque abre uma folha com as opções em `ListTile`, a primeira sendo "Qualquer país" ou "Qualquer nota". Tocar já aplica e fecha: não há botão "Aplicar". Fechar sem escolher não muda nada.
- **País:** lista curta e fixa, o Brasil primeiro e o resto em ordem alfabética. **Nota:** 6, 7 ou 8 para cima, com pelo menos 50 votos no TMDB, para um voto sozinho não passar.
- **Meus streamings (sessões 056 e 069):** o primeiro chip, sem a seta. O toque sempre abre a escolha (`streamings.md`), e a volta deixa o filtro ligado com o que está marcado; sem serviço nenhum, desligado. Sem mudança, a grade não é pedida de novo. Ligado, o chip ganha um "x" com 48dp de largura de toque e a dica "Desligar “Meus streamings”", que desliga sem mexer nos serviços. Antes o toque ligava e desligava, e a escolha ficava em "Trocar serviços": o usuário tocava no chip para trocar os serviços e via outro título ser sorteado.
- **Mais filtros (sessões 059 e 060):** década, tema e, conforme o tipo, duração, classificação e estúdio (filmes) ou emissora (séries) ficam atrás do chip "Mais filtros", porque tantos chips tomariam o lugar dos pôsteres. O toque troca esse chip pelos outros, que continuam à vista até sair da grade, e leva o foco ao primeiro. Nas séries não há classificação, que o TMDB não filtra, nem duração, que seria a do episódio.
- **Tema, estúdio e emissora (sessão 060):** listas curtas e fixas no app, em ordem alfabética, porque as palavras-chave do TMDB só existem em inglês. Cada opção foi conferida no app pelos títulos que traz. "Emissora" inclui os serviços de streaming que lançaram a série; para ver o que está disponível onde a pessoa assina, o filtro é "Meus streamings".
- **Classificação:** "Livre" ou "Até N anos", pela classificação do Brasil. Não há "Até 6 anos": falta confirmar que o TMDB a aceita no filtro, e uma opção que sempre volta vazia confunde. Filme sem classificação no TMDB fica de fora.
- **Duração na grade:** vale o filtro do TMDB, que deixa passar alguns filmes pouco acima do limite. Só o sorteio confere título por título.
- **Vazio com filtro:** "Nenhum filme com esses filtros." e o botão "Limpar filtros", no lugar do "Tentar de novo".
