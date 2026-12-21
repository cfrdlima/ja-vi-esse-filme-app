# 028 — Os streamings da pessoa ficam no aparelho

**Data**: 2026-12-16 · **Status**: aceita

## Contexto
O filtro "Meus streamings" (Fase 8) precisa saber quais serviços a pessoa assina. O TMDB filtra por eles no `/discover` (`with_watch_providers`, `watch_region`, `with_watch_monetization_types`) e lista os que existem em cada país em `/watch/providers/movie` e `/watch/providers/tv`.

## Opções consideradas
Onde guardar a escolha:
1. **No aparelho (`shared_preferences`).** Funciona sem conta, e nada novo vai para o servidor. Num aparelho novo, a pessoa escolhe de novo.
2. **No Firestore.** Acompanha a conta, mas só serve a quem tem conta, e pede regras, testes, exclusão e política de dados novos.

De onde vem a lista de serviços:
1. **Do TMDB, a cada abertura da tela.** Acompanha serviços que nascem e mudam de nome.
2. **Fixa no app.** Sem carregamento, mas envelhece, e um código errado só apareceria como uma grade vazia.

## Decisão
Opção 1 nas duas.

- A escolha é **uma só**, para filmes e séries, guardada como uma lista de ids do TMDB na chave `my_streamings`. Não depende da conta: sair ou excluir a conta não a apaga.
- As duas listas do TMDB viram uma, sem repetição, na ordem de destaque no Brasil. O plano com anúncios some quando o serviço principal está na lista, como nos Detalhes.
- O filtro vale para o que está **na assinatura ou de graça** (`flatrate|free|ads`). Aluguel e compra ficam de fora: não é o que "meus streamings" promete.
- ~~O chip liga e desliga o filtro. Sem nenhum serviço escolhido, ele abre a escolha. Depois, ela se muda no Perfil.~~ **Emenda de 2026-12-21 (sessão 069):** o chip sempre abre a escolha, a volta liga o filtro, e o "x" do chip desliga. No uso real, quem tocava no chip queria trocar os serviços.
- O `SharedPreferences` é usado na API antiga (`getInstance`), porque testar a nova (`SharedPreferencesAsync`) pede importar o pacote de plataforma, que seria outra dependência declarada.

## Consequências
- Dependência nova: `shared_preferences`, já prevista na stack do `CLAUDE.md`.
- A política de privacidade passa a dizer que a escolha fica no aparelho e que o TMDB recebe os serviços quando o filtro está ligado.
- A lista do TMDB inclui serviços que só alugam ou vendem. Marcar só um deles pode dar uma grade vazia, e o vazio oferece "Limpar filtros".
- Um serviço que sair da lista do TMDB continua na escolha sem aparecer para desmarcar. É raro, e o "x" do chip desliga o filtro. Tirar sozinho o que sumiu apagaria a escolha numa resposta incompleta do TMDB.
- A lista e o filtro usam dados do JustWatch: a tela da escolha mostra o crédito.
