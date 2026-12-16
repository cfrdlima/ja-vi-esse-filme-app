# Sessão 041 — Fase 5: Estante das séries, telas

**Data**: 2026-12-15 · **Branch**: `feature/041-estante-das-series-telas` · **Status**: aberta

## Objetivo
Marcar séries, com nota e dia, nos Detalhes, e ver as séries marcadas na Estante pelo seletor "Filmes | Séries", com abas de nome curto e ícone. Na mesma entrega, os streams das séries fecham no logout, e a política de privacidade e a página de exclusão citam as séries.

## Checklist

### Montagem e logout
- [x] RED/GREEN: `ShelfRepository` das séries montado no `main.dart` e entregue às telas sem se confundir com o dos filmes (sem Firebase, o indisponível)
- [x] RED/GREEN: `closeUserDataStreams` fecha também as séries, e a falha de um não deixa os outros ouvindo

### Detalhes da série
- [x] Override `detalhes.md` atualizado (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: marcar, desmarcar, nota e dia na série gravam na Estante das séries, e nunca na dos filmes
- [x] RED/GREEN: a série não mostra "Adicionar à lista" (decisão 026)
- [x] RED/GREEN: título vazio ou id inválido não mostra as marcas

### Estante
- [x] Override `estante.md` atualizado (consulta à `ui-ux-pro-max`)
- [x] RED/GREEN: abas "Já vi", "Quero ver", "Favoritos" e "Listas" com ícone, sem rolar na fonte normal e rolando com a fonte grande; os mesmos nomes nos botões dos Detalhes
- [x] RED/GREEN: seletor "Filmes | Séries" no topo, que começa em Filmes; Séries sem a aba Listas
- [x] RED/GREEN: grade das séries com os 4 estados e textos próprios (vazio, cópia vencida, teto)
- [x] RED/GREEN: o toque abre os Detalhes da série na pilha da Estante, com o Hero das séries
- [x] RED/GREEN: a cópia vencida da série é renovada pelo `TmdbSeriesCopySource`
- [x] REFACTOR: nomes neutros no que a grade usa igual para filmes e séries

### Textos
- [x] RED/GREEN: `profileDeleteAccountHint`, convites para entrar, `failureSignInRequired` e resumo da tela Sobre citam as séries
- [x] `docs/PRIVACIDADE.md`: seções 2, 3.1 a 3.5, 4, 6, 7, 8, 9 e 12 (versão e vigência)
- [x] `docs/EXCLUSAO-DA-CONTA.md` com as marcas, a nota, o dia e a cópia das séries

### Fechamento
- [x] `flutter analyze` e `flutter test`
- [x] Emulador: fluxo completo, fonte grande, e um filme e uma série com o mesmo id
- [x] `/revisar` (toca auth e storage: `security-auditor`)
- [x] Política e página de exclusão publicadas (decisão 006), com a confirmação do usuário, antes de qualquer APK
- [ ] Avisar o usuário: atualizar juntos todos os aparelhos da família

### Achados do `/revisar` aceitos
- [x] RED/GREEN (bloqueante): trocar de aba depois de mudar entre filmes e séries lançava uma exceção por quadro
- [x] Abas medidas com a Inter real em 320, 360 e 412 dp
- [x] RED/GREEN: a medição das abas conta o "texto em negrito" do Android
- [x] RED/GREEN: o switch dos relatórios de erro cita as séries
- [x] RED/GREEN: a tela da lista lê a fonte das cópias pelo `ByMediaKind`
- [x] Política e página de exclusão: TMDB, prazo da limpeza mensal, pedido por e-mail, resumo da 2.2 e onde o login começa

## Decisões

## Commits

## Notas
- **Emulador (16/12, conta real, marcas de teste apagadas no fim):** a série Breaking Bad e o filme O Espelho têm o mesmo id no TMDB (1396). Marcar, dar nota e dia e desmarcar a série não mexeu no filme, e a Estante voltou ao que era antes do teste. Abas, troca entre filmes e séries e Detalhes abertos pela Estante conferidos sem corte, também com a fonte em 2x. O logout não deixou erro de permissão no log.
- **Não conferido no emulador:** TalkBack no seletor e exclusão da conta com séries marcadas (só nos testes automáticos).
- A vigência da política 2.2 passou de 15 para 16 de dezembro, o dia em que ela foi publicada.
- **Publicação (16/12, decisão 006):** política 2.2 e página de exclusão no repositório de suporte, commit `9b1e87f`, sem os comentários internos, gitleaks limpo e as duas páginas conferidas no ar.
