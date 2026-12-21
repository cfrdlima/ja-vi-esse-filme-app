# Política de Privacidade — Já vi este filme ?

**Versão:** 2.5 · **Vigência:** a partir de 21 de dezembro de 2026

<!--
Fonte da verdade da política (decisões 006 e 016). Toda sessão que mudar o que
o app coleta, guarda ou envia atualiza este arquivo e a versão/vigência acima.
Pendências que dependem de decisões futuras ficam no dev/PLANO.md, e não aqui:
o teste test/docs/privacy_policy_test.dart barra neste arquivo o marcador
literal que ele procura. A cópia publicada sai sem estes comentários.
A 2.0 (sessão 026) cobre a conta Google, as marcas no Firestore e a exclusão
da conta, e substitui a 1.0 para todas as versões do app. A sessão 028 acrescentou
à 2.0 a nota e o dia em que assistiu (decisão 018), a sessão 029 as listas
personalizadas (decisão 019) e a 032 os relatórios de erro (decisão 022). A
2.0 foi publicada na sessão 033, em 3 de dezembro de 2026. A 2.1 (sessão 034,
decisão 023) acrescenta o App Check (seção 3.5), que só fala com o Google
quando o app usa a conta: a prova de rede sem conta da 034 (abertura,
Estante, Perfil e Detalhes) só viu os hosts do TMDB. A 2.1 foi publicada em
11 de dezembro de 2026. A 2.2 (sessão 041, decisão 026) acrescenta as séries:
buscadas, abertas e marcadas. A 2.2 foi publicada em 16 de dezembro de 2026.
A 2.3 (sessão 049, decisão 027) acrescenta o que os Detalhes e os gêneros pedem
ao TMDB, e corrige quais imagens são baixadas. A 2.3 foi
publicada em 16 de dezembro de 2026.
A 2.4 (sessões 054 a 062, Fase 8) acrescenta os filtros, o sorteio, "Meus
streamings", a busca de pessoas, os atores em alta e as fotos. A 2.4 foi
publicada em 16 de dezembro de 2026.
A 2.5 acrescenta os filtros do sorteio (sessão 066) e o comentário (sessão 067,
decisão 029). Ainda não foi publicada: sai antes do APK, com a vigência acertada.
-->

Esta política explica quais dados o app **Já vi este filme ?** trata, para quê, com quem eles são compartilhados e como você pode exercer seus direitos, conforme a Lei Geral de Proteção de Dados (Lei nº 13.709/2018, LGPD). Ao criar a conta, você passa a usar o serviço da Estante como ele está descrito aqui.

## 1. Quem é o responsável

O app é um projeto independente de **Claudinei de Lima**, pessoa física, que é o controlador dos dados tratados pelo app. O contato está na seção 10.

Por ser agente de tratamento de pequeno porte (Resolução CD/ANPD nº 2/2022), o controlador não indicou encarregado. O canal de comunicação da seção 10 cumpre essa função.

O app usa a API do **The Movie Database (TMDB)**, mas não é endossado, certificado nem aprovado pelo TMDB. O TMDB é um serviço de terceiros com política de privacidade própria (seção 6).

## 2. Resumo

- O app **não tem servidor próprio**. O seu aparelho busca os dados de filmes e séries direto no TMDB.
- A **conta é opcional** e só existe se você entrar com o Google. Sem conta, você busca e abre filmes e séries normalmente; fora do aparelho, só o TMDB recebe o necessário para mostrá-los (seção 3.1) e, se você ligar os relatórios de erro, o Google recebe os relatórios (seção 3.3).
- Com a conta, o app também prova ao Google que é o app original, rodando num aparelho íntegro, antes de acessar a conta e os filmes e séries marcados (seção 3.5).
- Com a conta, os dados dela e os filmes e as séries que você marca ficam guardados no **Firebase**, um serviço do Google; os filmes e as séries marcados ficam em servidores em São Paulo (seção 3.2).
- O app **não usa** analytics, anúncios, localização, câmera, microfone nem contatos.
- O app **não vende** dados. Ele só os compartilha com o TMDB, que fornece o conteúdo, e com o Google, que opera o login, o armazenamento da conta, a verificação do app, o e-mail de contato e, se você ligar, os relatórios de erro (seção 6).
- Os **relatórios de erro** começam desligados. Só são enviados se você ligar em **Perfil › Enviar relatórios de erro** (seção 3.3).
- Você pode **excluir a conta** a qualquer momento, pelo app ou por e-mail (seção 8).

## 3. Quais dados são tratados

### 3.1 Busca e navegação

Para mostrar as listas do Descobrir e para buscar e abrir filmes e séries, o aparelho se conecta diretamente aos servidores do TMDB (`api.themoviedb.org` e `image.tmdb.org`). Nessas conexões, o TMDB recebe:

- o **endereço IP** e dados técnicos da conexão;
- os **termos de busca** que você digita (usados para achar filmes, séries e pessoas), as listas que você abre no Descobrir, os **gêneros que você toca na Buscar**, os **filtros** (país, nota, década, duração, classificação, tema, estúdio e emissora) que você escolhe neles, o pedido de sugestões que sai ao abrir "O que ver hoje?", com o gênero e os filtros que você escolher nele, os **serviços de streaming** que você marcou, se ligar o filtro "Meus streamings", e até onde você rola cada uma dessas listas;
- os identificadores dos **filmes e das séries que você abre**, das **pessoas do elenco que você abre**, dos atores e diretores que você abre pela Buscar e das **temporadas das séries que você abre** (só ao tocar na temporada), e os dos filmes que o app confere no sorteio de "O que ver hoje?", quando você escolhe uma duração ou uma classificação;
- o pedido dos **atores em alta na semana** e das fotos deles, quando você abre a Buscar;
- o pedido da **lista de serviços de streaming** do Brasil, quando você abre "Meus streamings";
- o identificador da **coleção do filme**: quando você abre um filme que faz parte de uma saga, o app pede sozinho os outros filmes dela;
- os pedidos das **imagens** das telas que você abre e que ainda não estão guardadas no aparelho: pôsteres, inclusive os da sua Estante, fotos de pessoas, logos dos serviços de streaming e fotos dos filmes e das séries. Ao buscar, o app baixa as fotos das pessoas encontradas. Ao abrir um filme ou uma série, o app baixa de uma vez as imagens dos Detalhes (logos de onde assistir, elenco, as primeiras fotos, saga, temporadas e recomendados), mesmo as que ainda não rolaram para a vista; as outras fotos são baixadas quando você passa a faixa ou a tela cheia;
- se você tem conta, os identificadores dos filmes e das séries marcados com a cópia vencida: quando você abre a Estante, o app pede ao TMDB os dados deles, mesmo sem você abri-los (seção 3.2).

As requisições se identificam com uma credencial do próprio app, e não com uma credencial sua. O app não manda ao TMDB nenhum dado da sua conta e não guarda o seu histórico de busca.

Os **serviços que você marca em "Meus streamings"** ficam guardados só no aparelho, com ou sem conta, e não vão para o Firebase. O TMDB os recebe apenas com o filtro ligado.

Para a navegação ser mais rápida e gastar menos dados, o app guarda temporariamente no aparelho as **imagens das telas que você abre** (pôsteres, fotos de pessoas, logos dos serviços de streaming e fotos dos filmes e das séries) e um índice com o endereço de cada imagem. Esse cache fica só no aparelho e não vai para ninguém. A limpeza acontece enquanto o app está em uso: as imagens sem uso há mais de 30 dias saem na próxima vez que você abre o app, e o cache fica em torno de 200 imagens, podendo passar disso por até um dia. O Android também pode apagá-lo quando precisar de espaço. Para apagar o cache na hora, veja a seção 8.

<!-- Os números do cache (30 dias, cerca de 200 imagens) são o padrão do flutter_cache_manager 3.4.5, dependência transitiva do cached_network_image. Conferir a cada atualização do pacote (checklist de release). -->

### 3.2 Conta, filmes e séries marcados (opcional)

Para entrar, você toca em "Entrar com o Google" no Perfil ou na Estante, ou ao marcar um filme ou uma série sem conta, e escolhe uma conta no seletor do Google. O app não recebe a sua senha. A conta no app nasce no **Firebase Authentication** na primeira vez que você escolhe a conta no seletor, e guarda:

- o **nome**, o **e-mail**, se o e-mail foi verificado, e o **endereço da foto** da sua conta Google;
- o **identificador da sua conta Google** e um **identificador** da conta no app, criado pelo Firebase;
- as **datas de criação** da conta e do **último acesso**.

O Google também registra os **endereços IP** dos acessos ao login (seção 7).

A foto é baixada direto dos servidores do Google (`googleusercontent.com`), que recebem o IP e os dados técnicos do aparelho. Ela fica só na memória do app enquanto ele está aberto.

Com a conta, cada filme e cada série que você marca como **Já vi**, **Quero ver** ou **Favorito** vira um registro no **Cloud Firestore**, na região de São Paulo (`southamerica-east1`), com:

- o identificador do filme ou da série no TMDB;
- as **datas** em que cada marca entrou;
- uma **cópia do título e do caminho do pôster**, vinda do TMDB, com a data da cópia. O app nunca guarda a imagem do pôster no Firestore;
- se você quiser, no que você já viu, a sua **nota** (de meia a cinco estrelas), o **dia em que assistiu** e um **comentário** curto, de até 200 caracteres (alguns emojis contam como 2). O dia só é guardado quando você o escolhe. O comentário não aparece para outras pessoas no app, mas é guardado como você digitou, e o responsável pelo app pode vê-lo ao atender um pedido seu (seção 3.4): não escreva nele dados de outras pessoas nem nada que você não queira guardar. A nota, o dia e o comentário só existem com a marca Já vi e são apagados quando você a tira;
- só nos filmes, as **listas** em que você pôs o filme, com a data em que ele entrou em cada uma.

Cada **lista personalizada** que você cria também vira um registro no Firestore, na mesma região, só com o **nome** que você escreveu (até 50 caracteres; alguns emojis contam como 2) e o identificador da lista. Não escreva no nome dados seus ou de outras pessoas: ele é guardado como você digitou. Um filme pode estar numa lista sem nenhuma marca; nesse caso o registro dele guarda a cópia do título e do pôster como os filmes marcados.

A marca vale para a série inteira: o app não guarda temporadas nem episódios. As listas são só de filmes.

Quando você desmarca a última marca de uma série, o registro dela é apagado. Quando você desmarca a última marca de um filme que não está em nenhuma lista, ou o tira da última lista sem que ele tenha marca, o registro dele é apagado. Ao apagar uma lista, o app tira a lista de todos os filmes dela e só depois apaga o nome; os filmes continuam nas marcas e nas outras listas. Um filme pode ficar ligado a uma lista que não existe mais (por exemplo, posto nela sem internet num aparelho enquanto outro aparelho a apagava): a limpeza mensal o tira dessa lista e apaga o registro dele se ficar sem marca e sem lista. A cópia do título e do pôster é escrita quando você marca o filme ou a série. Depois de 6 meses ela fica vencida e não aparece como atual: quando o filme ou a série aparece na Estante com a cópia vencida (só nas páginas carregadas, até 200 por aba), o app a renova pelo TMDB (seção 3.1). Uma limpeza feita uma vez por mês renova pelo TMDB as cópias vencidas que a Estante não renovou; nela, o TMDB recebe só os identificadores desses filmes e séries, sem nenhum dado da conta. Se o TMDB informar que um filme ou uma série não existe mais, ele sai da sua Estante e das suas listas, com as marcas, a nota, o dia e o comentário (seção 7).

No aparelho, o app guarda uma **cópia local** das marcas, das notas, dos dias, dos comentários, das listas e dos nomes delas, dos títulos e dos caminhos dos pôsteres, e o que você muda sem internet (marcas, notas, dias, comentários, listas criadas, renomeadas e filmes postos ou tirados delas) fica guardado até chegar ao servidor. Apagar uma lista precisa de internet. A sessão da conta (o token do login, com o nome, o e-mail e o endereço da foto) fica nos arquivos privados do app, protegidos pelo sistema do Android. Ao sair da conta, o app remove essa cópia local (seção 7).

O SDK do Firebase Authentication escreve o identificador da conta no log do sistema do aparelho. O app não envia esse log a ninguém.

### 3.3 Erros e falhas

Os relatórios de erro são **opcionais e começam desligados**. Com eles desligados, o app não envia nada sobre erros e não grava os erros dele no log do sistema do aparelho.

Se você ligar **Perfil › Enviar relatórios de erro**, a cada erro inesperado o app envia ao **Firebase Crashlytics**, do Google:
- a mensagem e o caminho do erro no código. Nos erros do código do app, credenciais e e-mails são mascarados antes de sair do aparelho. Nas falhas do próprio sistema Android ou de bibliotecas dele, que derrubam o app, a mensagem vai como o sistema a escreveu;
- dados técnicos que o Crashlytics coleta sozinho: o identificador e a versão do app, o nome e a versão do sistema, o modelo do aparelho, a arquitetura do processador, a memória e o espaço em disco, se o aparelho tem root e a data e a hora do erro;
- dois identificadores aleatórios desta instalação do app (o UUID de instalação do Crashlytics e o ID de instalação do Firebase), que servem para contar quantos aparelhos tiveram o mesmo erro.

O app **não põe** no relatório o seu nome, e-mail, foto, o identificador da conta, as buscas, os filmes e as séries marcados, as notas nem os comentários. Uma falha do sistema pode citar, na mensagem dele, o caminho interno de um registro da conta, que inclui o identificador dela. Funciona com ou sem conta.

Antes de ligar, o app apaga os erros que o Crashlytics tenha guardado no aparelho, para nada de antes da sua escolha ser enviado. Ao desligar, o envio para na hora e os relatórios que ainda não saíram são apagados. Se a gravação da escolha falhar, o app avisa e oferece tentar de novo, e o switch mostra a escolha anterior, que é a que continua valendo. Se a falha for ao desligar, o app já para de enviar os erros do código dele até ser fechado, mas as falhas do sistema e as próximas aberturas seguem a escolha anterior até você desligar de novo.

O Android e o Google Play podem coletar relatórios de falha por conta própria, conforme as configurações de diagnóstico do seu aparelho.

### 3.4 Pedidos por e-mail

Quando você escreve para o e-mail da seção 10 (por exemplo, para pedir a exclusão da conta ou o acesso aos seus dados), recebemos o seu endereço de e-mail e o que você escrever. O e-mail de contato é uma conta do Gmail, do Google. Para atender um pedido sobre a conta, o responsável pelo app vê no console do Firebase o e-mail, o identificador da conta e os filmes e as séries marcados, com as notas, os dias e os comentários, e as listas, com os nomes.

### 3.5 Verificação do app (App Check)

Para impedir que um app falso ou modificado use o login e o armazenamento da conta (e esgote o serviço para todos), o app usa o **Firebase App Check**, do Google. Quando o app precisa falar com o Firebase Authentication ou com o Cloud Firestore, ou seja, quando você entra, sai, abre a Estante ou as listas, ou quando a conta já está aberta ao abrir o app, o aparelho pede ao **Google Play Services** um atestado do **Play Integrity** e o troca no Firebase App Check por um comprovante temporário, que vai junto com cada acesso à conta. O comprovante é renovado de tempos em tempos enquanto o app está aberto. Sem conta, o app não faz essa verificação; se você sair da conta, a renovação pode continuar até o app ser fechado.

Para o atestado, o Google recebe:
- o **nome do pacote**, a **versão** e o **certificado de assinatura** do app;
- se o app foi instalado pelo Google Play e a **licença** do app para as contas Google do aparelho;
- um **atestado do aparelho**, gerado pelo Google Play Services, que diz se ele é um Android íntegro;
- o **endereço IP** e dados técnicos da conexão.

O app não põe no atestado o seu nome, o e-mail, as buscas nem os filmes e as séries marcados. O Firebase App Check não guarda o atestado, e o comprovante vale por 1 hora. O Play Integrity apaga os dados dele depois de um prazo fixo definido pelo Google.

Se a verificação falhar (por exemplo, num aparelho modificado), o Google pode recusar o acesso à conta. Descobrir, Buscar e Detalhes continuam funcionando.

## 4. Para que os dados são usados e com qual base legal

| Dado | Finalidade | Base legal (LGPD, art. 7º) |
|---|---|---|
| IP, termos de busca, listas do Descobrir, gêneros, filtros, serviços de streaming do filtro "Meus streamings", filmes, séries, temporadas e pessoas que você abre, coleção do filme aberto e imagens dessas telas, recebidos pelo TMDB | Buscar e exibir as informações de filmes e séries que você pede | Execução de contrato ou de procedimentos ligados a ele, a seu pedido (inciso V): o app só envia ao TMDB o necessário para entregar o conteúdo que você pede |
| IP e identificadores dos filmes e das séries marcados com a cópia vencida, recebidos pelo TMDB ao abrir a Estante | Manter atualizados o título e o pôster dos filmes e das séries da sua Estante | Execução de contrato (inciso V): é parte do serviço da Estante que você usa com a conta |
| Nome, e-mail, endereço da foto, identificadores e datas da conta | Entrar com o Google, mostrar a conta no Perfil e ligar as marcas a ela | Execução de contrato (inciso V) |
| Filmes e séries marcados, datas das marcas, nota, dia em que assistiu e comentário, e cópias do título e do pôster | Guardar e mostrar a sua Estante em qualquer aparelho em que você entrar, e pular o que você já viu em "O que ver hoje?" | Execução de contrato (inciso V) |
| Nomes das listas, filmes de cada lista e datas em que entraram | Guardar e mostrar as suas listas em qualquer aparelho em que você entrar | Execução de contrato (inciso V) |
| Cópia local das marcas, com as notas, os dias e os comentários, das listas e sessão da conta no aparelho | Mostrar a Estante rápido e guardar o que você muda sem internet | Execução de contrato (inciso V) |
| Mensagens dos pedidos por e-mail | Atender o pedido e guardar o registro de que ele foi atendido | Atender um pedido sobre os seus dados: cumprimento de obrigação legal (inciso II). Guardar o registro: exercício regular de direitos (inciso VI) |
| Relatórios de erro enviados ao Firebase Crashlytics (mensagem e caminho do erro, dados técnicos do aparelho e identificadores aleatórios da instalação) | Encontrar e corrigir falhas do app | Consentimento (inciso I): só com o switch ligado, e você revoga desligando-o |
| Atestado do Play Integrity (pacote, versão e certificado do app, licença, atestado do aparelho e IP) e comprovante do App Check, recebidos pelo Google | Garantir que só o app original, num aparelho íntegro, acesse a conta e os filmes e as séries marcados, e que o serviço não seja esgotado por abuso | Execução de contrato (inciso V): só acontece quando você usa a conta, e protege o serviço da Estante que você usa com ela |
| Serviços marcados em "Meus streamings", guardados só no aparelho | Lembrar os serviços que você assina, para os filtros da Buscar e de "O que ver hoje?" | Execução de contrato ou de procedimentos ligados a ele, a seu pedido (inciso V) |
| Cache local de pôsteres, fotos de pessoas, logos dos serviços de streaming, fotos dos filmes e das séries e índice com o endereço das imagens | Deixar a navegação mais rápida e gastar menos dados | Legítimo interesse (inciso IX); fica só no aparelho |

Este app não usa seus dados para publicidade, perfil de consumo nem treinamento de modelos de IA.

## 5. Links externos

Ao abrir um trailer (YouTube) ou esta política (GitHub Pages), você sai do app. A partir daí vale a política de privacidade de quem mantém o serviço. O app só abre links de endereços conferidos.

As páginas desta política e de suporte ficam no GitHub Pages e carregam um script do cdnjs, da Cloudflare. O GitHub e a Cloudflare recebem o IP e os dados técnicos de quem abre as páginas.

## 6. Compartilhamento e transferência internacional

Dois terceiros recebem dados pelo app:

- **TMDB**, que fornece o conteúdo. O seu aparelho envia a ele os dados da seção 3.1, que ele trata conforme a [política de privacidade do TMDB](https://www.themoviedb.org/privacy-policy).
- **Google**, como operador. Se você entrar com a conta, o Firebase Authentication e o Cloud Firestore guardam os dados da seção 3.2 em nome do app, e o Firebase App Check e o Play Integrity verificam o app e o aparelho (seção 3.5). Se você ligar os relatórios de erro, o Firebase Crashlytics recebe os dados da seção 3.3, conforme os termos de tratamento de dados do Firebase e do Google Cloud e a [política de privacidade do Google](https://policies.google.com/privacy). As mensagens que você manda ao e-mail de contato ficam no Gmail. A sua conta Google em si continua sendo tratada pelo Google, conforme a política dele.

Os filmes e as séries marcados ficam no Cloud Firestore em São Paulo. O Firebase Authentication, o Firebase App Check, o Play Integrity, o Gmail e o TMDB processam dados em servidores de vários países, inclusive nos Estados Unidos, então os dados da conta, o atestado do app e do aparelho, as mensagens de contato e os dados enviados ao TMDB são transferidos para fora do Brasil. A transferência é necessária para entregar o serviço que você pede e atender os seus pedidos (LGPD, art. 33, IX, combinado com o art. 7º, incisos II e V). O Firebase Crashlytics é um serviço global do Google, que pode processar os relatórios de erro em qualquer local do Google Cloud. Essa transferência só acontece com o seu consentimento específico, dado ao ligar o switch (LGPD, art. 33, VIII).

## 7. Por quanto tempo os dados ficam guardados

- **Cache de imagens:** as imagens sem uso há mais de 30 dias saem na próxima vez que o app é aberto, e o cache fica em torno de 200 imagens (seção 3.1).
- **Meus streamings:** no aparelho, até você desmarcar os serviços, limpar o armazenamento do app ou desinstalá-lo. Sair da conta ou excluí-la não apaga essa escolha.
- **Conta, filmes e séries marcados:** enquanto a conta existir. Cada filme fica até você desmarcar a última marca dele e tirá-lo da última lista, e cada série, até você desmarcar a última marca dela, ou até a limpeza mensal saber pelo TMDB que o título não existe mais. A cópia do título e do pôster vence com 6 meses, e a limpeza mensal renova as cópias vencidas, em geral em até cerca de 7 meses desde que foram escritas. Se o TMDB não responder ou responder sem o título, a cópia fica até uma próxima limpeza, e o app não a mostra como atual.
- **No aparelho, com a conta:** a cópia local e a sessão ficam até você sair da conta. Ao sair, o app remove a cópia local do Firestore. Isso não é um apagamento seguro: os arquivos não são sobrescritos. As marcas, as notas, os dias e os comentários feitos sem internet que ainda não chegaram ao servidor são apagados ao sair, e o app avisa antes. Se a limpeza falhar, a cópia fica até a próxima vez que você abrir o app sem conta, quando ele tenta de novo, ou até você usar "Limpar armazenamento" nas configurações do Android.
- **Depois da exclusão da conta:** o Google remove os dados dos sistemas ativos e dos backups em até cerca de **180 dias**, e guarda os IPs dos acessos ao login por algumas semanas.
- **Outros aparelhos:** se a conta estiver aberta em outro aparelho, ele guarda a cópia local das marcas até você sair da conta nele, ou até você abrir o app de novo depois que a conta deixou de existir. Saia da conta nos outros aparelhos antes de excluir. Uma marca feita em outro aparelho logo depois da exclusão pode ficar guardada sem conta ligada a ela, e uma versão do app anterior às séries não apaga as séries marcadas ao excluir a conta. A limpeza mensal apaga esses dados, e você também pode pedir por e-mail (veja a página [Excluir a conta](https://cfrdlima.github.io/ja-vi-esse-filme-suporte/excluir-conta/)).
- **Relatórios de erro:** o Firebase Crashlytics guarda os relatórios e o UUID de instalação do Crashlytics por **90 dias** e depois começa a removê-los dos sistemas ativos e dos backups. O ID de instalação do Firebase fica no Google sem prazo definido, porque o app não pede a remoção dele; para trocá-lo por um novo, use "Limpar armazenamento" nas configurações do Android ou desinstale o app. Desligar o switch não apaga os relatórios que já foram enviados.
- **Verificação do app:** o Firebase App Check não guarda o atestado, e o comprovante expira em 1 hora. O Play Integrity apaga os dados do atestado depois de um prazo fixo definido pelo Google (seção 3.5).
- **Pedidos por e-mail:** as mensagens de cada pedido ficam por **6 meses** depois do atendimento, como registro, e depois são apagadas.
- **No TMDB:** pelo prazo definido na política de privacidade do TMDB.
- O app **não faz backup** dos seus dados na nuvem do Android nem os transfere para outro aparelho. Ao entrar em outro aparelho, as marcas voltam pela conta.

## 8. Seus direitos

Pela LGPD (art. 18), você pode pedir:
- confirmação de que há tratamento;
- acesso aos dados;
- correção de dados incompletos, inexatos ou desatualizados;
- anonimização, bloqueio ou eliminação de dados desnecessários ou excessivos;
- portabilidade;
- eliminação dos dados tratados;
- informação sobre com quem os dados são compartilhados.

Você também pode se opor a um tratamento baseado em legítimo interesse.

- **Excluir a conta:** no app, vá em **Perfil › Excluir conta**, confirme e escolha a sua conta Google de novo. O app apaga os filmes e as séries marcados, com as notas, os dias e os comentários, as listas, as cópias do TMDB e a conta no Firebase, tenta revogar o acesso do app à sua conta Google e remove a cópia local do aparelho. Se a revogação não acontecer, remova o acesso em <https://myaccount.google.com/permissions>. Se a conexão cair no meio, a conta pode continuar existindo com parte dos filmes e das séries, ou sem nenhum, até você tentar de novo. Sem o app, peça por e-mail. O passo a passo, o que é apagado e o que fica por um tempo estão na página [Excluir a conta](https://cfrdlima.github.io/ja-vi-esse-filme-suporte/excluir-conta/).
- **Relatórios de erro:** desligue em **Perfil › Enviar relatórios de erro** quando quiser. Isso revoga o consentimento: o envio para e os relatórios ainda no aparelho são apagados.
- **Sair da conta:** em **Perfil › Sair**. As marcas continuam na conta e voltam quando você entrar de novo.
- **Corrigir os dados da conta:** o nome, o e-mail e a foto vêm da sua conta Google. Corrija-os na própria conta Google. Se o app continuar mostrando o dado antigo, peça a correção por e-mail.
- **Portabilidade e acesso:** peça por e-mail, e mandamos os seus filmes e séries marcados, com as datas, as notas, os dias e os comentários, e as suas listas, num arquivo.
- **Dados no aparelho:** para apagar todos os dados locais, use "Limpar armazenamento" nas configurações do Android ou desinstale o app. "Limpar cache" apaga as imagens guardadas, e o índice delas só sai com "Limpar armazenamento".
- **Outros pedidos sobre este app:** use o e-mail da seção 10. A resposta sai em até 15 dias.

## 9. Segurança

- Todas as conexões usam HTTPS, e o app recusa tráfego sem criptografia.
- O login é feito pelo Google, e o app não recebe nem guarda a sua senha.
- As regras do Firestore só deixam a própria conta ler e escrever os seus filmes e séries marcados.
- O Firebase App Check recusa o acesso à conta de apps falsos ou modificados (seção 3.5).
- O app não pede nenhuma permissão durante o uso. Ao instalar, o Android registra as permissões que o app e as bibliotecas do Google declaram: acesso à internet e ao estado da rede; biometria e impressão digital, de uma biblioteca do Android para credenciais usada pelo login (o app não usa a sua biometria); e leitura de configurações do Google Play Services, de uma biblioteca de proteção contra abuso do Firebase Authentication.

## 10. Contato

- **Pedidos sobre seus dados** (acesso, correção, eliminação, exclusão da conta e outros da seção 8): e-mail **xbtechnologies.app@gmail.com**. Esse é o canal privado. Use-o para tudo o que envolva dado pessoal. Para pedidos sobre a conta, escreva do endereço da conta Google que você usa no app: antes de agir, mandamos a esse endereço um pedido de confirmação.
- **Dúvidas gerais, sugestões e problemas:** [Issues do repositório de suporte do app no GitHub](https://github.com/cfrdlima/ja-vi-esse-filme-suporte/issues). As Issues são públicas, então **não coloque dados pessoais nelas**.

Se não estiver satisfeito com a resposta, você pode reclamar à Autoridade Nacional de Proteção de Dados (ANPD).

## 11. Crianças e adolescentes

O app é destinado a pessoas a partir de **13 anos** e não é direcionado a crianças. Menores de 13 anos não devem usar o app nem criar a conta, mesmo com uma conta Google supervisionada pelos pais. Para entrar com a conta, vale também a idade mínima que o Google exige para ter uma conta Google no seu país. Se você souber que o app ou o canal de contato recebeu dados de uma criança, avise pelo e-mail da seção 10, e eles serão apagados.

## 12. Mudanças nesta política

Quando o app passar a tratar dados novos, esta política é atualizada antes da versão do app que traz a mudança, com nova versão e data de vigência. A versão em vigor fica em <https://cfrdlima.github.io/ja-vi-esse-filme-suporte/>.

A versão 2.0 substitui a 1.0, de 24 de outubro de 2026, e acrescenta a conta Google, os filmes marcados, a nota e o dia em que você assistiu, as listas personalizadas, a exclusão da conta e os relatórios de erro, enviados só se você ligar. A 2.1, de 11 de dezembro de 2026, acrescenta a verificação do app (seção 3.5). A 2.2 acrescenta as séries que você busca, abre e marca, com a nota e o dia em que assistiu, e passa a citar as listas de filmes e séries que você abre no Descobrir. A 2.3 acrescenta o que o TMDB recebe quando você toca num gênero, numa pessoa do elenco ou numa temporada, ou abre um filme de uma saga, e os logos dos serviços de streaming, e explica que, ao abrir um filme ou uma série, as imagens dos Detalhes são baixadas mesmo antes de aparecerem. A 2.4 acrescenta os filtros que você escolhe na grade de um gênero e no sorteio de "O que ver hoje?", o uso das suas marcas para o sorteio pular o que você já viu, a escolha de "Meus streamings", guardada só no aparelho, a busca de pessoas, com as fotos delas, os atores em alta na Buscar e as fotos dos filmes e das séries. A 2.5 acrescenta o comentário que você pode escrever no que já viu, os outros filtros que você pode escolher no sorteio, e que o app confere nele também a classificação dos filmes.
