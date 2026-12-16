# Override — Temporada da série

> Vale para a tela aberta ao tocar numa temporada nos Detalhes da série (sessão 047, decisão 027). O que não está aqui segue o `MASTER.md`.
> Consulta à `ui-ux-pro-max` na sessão 047: as buscas por lista expansível não trouxeram regra (nem `ux`, nem stack Flutter). Vale o `ux` "Truncation" da sessão 045 para a sinopse longa; o resto é padrão geral (fallback).

- **Tela própria, e não lista que abre no lugar:** tocar sempre abre, voltar sempre volta, como no resto do app.
- `AppBar` com o nome da temporada ("Temporada 1"). A barra das abas continua visível.
- **Lista vertical de episódios**, na ordem do TMDB, com a largura limitada a 640dp. Cada um: "1. Nome" (ou só "Episódio 1", sem nome próprio) em `titleMedium`, marcado como cabeçalho; a data e a duração em `bodyMedium` `onSurfaceVariant` ("17/04/2011 · 1 h 2 min"); a sinopse em `bodyLarge`, recolhida em 5 linhas com "Ler mais". O que o TMDB não mandar some.
- **Episódio sem tradução:** a sinopse some. Ao contrário da do filme e da série (decisão 008), a do idioma original pediria outra chamada por episódio.
- **Só leitura:** nada de marcar episódio. Sem a foto do episódio, que pode revelar a história e pesaria na rede.
- **Estados:** carregando (skeleton de linhas), não encontrada ("Temporada não encontrada."), erro com "Tentar de novo", vazio ("Nenhum episódio para mostrar.") e sucesso.
