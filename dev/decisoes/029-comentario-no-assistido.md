# 029 — Comentário curto da pessoa no que já assistiu

**Data**: 2026-12-21 · **Status**: aceita

## Contexto
Depois de usar o app, o usuário pediu um texto pequeno embaixo da nota. A decisão 018 deixou o comentário de fora e disse o que ele exigiria: decisão própria, tamanho máximo no domínio e nas regras, e revisão da política de privacidade. O que pesava contra era o texto livre: mais dado pessoal e mais espaço por documento. Desde então, entrou o App Check (decisão 023), e o uso ficou restrito à família (decisão 025).

## Opções consideradas
1. **Comentário da própria pessoa**, só para ela.
2. **Críticas do TMDB** embaixo da nota: quase todas em inglês, e com texto de terceiros para moderar.
3. **Comentário visível para a família**: exige leitura entre contas, que as regras negam por princípio (decisão 010).

## Decisão
- **Campo `comment` no documento do filme ou da série**, ao lado de `rating` e `watchedOn`. Só o dono lê e escreve.
- **De 1 a 200 caracteres, numa linha só.** O domínio troca a quebra de linha e os outros caracteres de controle por espaço; as regras os recusam. Os dois contam em unidades UTF-16. Sem comentário, o campo fica ausente.
- **Exige o `watchedAt`**, como a nota. Desmarcar o Assistido apaga a nota, o dia e o comentário no mesmo `update`, com aviso antes.
- **Gravar é um `update` só daquele campo**, sem mexer nas marcas nem na cópia do TMDB, e sem recriar o título que saiu da Estante.
- **Aparece só nos Detalhes.** A grade da Estante não muda.
- **O texto nunca vai para log, exceção ou relatório de erro.**

Esta decisão emenda a 018.

## Consequências
- **As regras vão para o Firebase antes do APK.** Sem elas, gravar o comentário é recusado.
- **Um APK anterior pode apagar o título inteiro.** Ao desmarcar o Já vi, ele não tira o `comment`; as regras recusam, e o app antigo entende que o documento ficou sem motivo e o apaga, com o Favorito e as listas. Só acontece se a mesma conta comentar num aparelho novo e desmarcar num antigo. A alternativa, aceitar o comentário sem o `watchedAt`, deixaria guardado um texto que a pessoa acha que apagou. Como na decisão 026, os aparelhos da família são atualizados juntos.
- A limpeza mensal e a exclusão da conta não mudam: a renovação da cópia preserva o comentário, o título que sumiu do TMDB é apagado com ele, e a exclusão apaga o documento inteiro.
- A política de privacidade 2.5 declara o comentário, e é publicada antes do APK.
