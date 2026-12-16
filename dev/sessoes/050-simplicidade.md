# Sessão 050 — Fase 7: Revisão de simplicidade

**Data**: 2026-12-16 · **Branch**: `feature/050-simplicidade` · **Status**: aberta

## Objetivo
Percorrer o app com a fonte grande, pensando em quem tem pouca prática com o celular, e corrigir o que confunde: o que parece botão e não é, opções demais numa tela, abas escondidas e textos com jargão.

## Checklist
- [x] Percorrer Descobrir, Buscar, Detalhes, Estante e Perfil sem conta, no emulador, com a fonte 1,5x
- [x] Ler todos os textos do app (`app_pt.arb`)
- [x] RED/GREEN: gêneros dos Detalhes em texto corrido, porque os rótulos eram iguais aos botões das marcas e não faziam nada
- [x] RED/GREEN: no máximo 3 trailers
- [x] RED/GREEN: abas da Estante sempre inteiras à vista, sem rolar, com qualquer fonte
- [x] RED/GREEN: textos sem "servidor", "tab" e "marca" onde dá para dizer mais simples
- [x] Overrides `detalhes.md`, `estante.md` e `perfil.md`
- [x] `flutter analyze` e `flutter test`
- [x] Emulador, sem conta
- [x] `/revisar`: nenhum bloqueante (a sessão não toca auth, storage nem rede)

### Achados do `/revisar` aceitos
- [x] RED/GREEN: dica visível de como tirar um filme da lista
- [x] RED/GREEN: valor da nota escrito ao lado das estrelas
- [x] RED/GREEN: vazios da Estante e da lista dizem o que fazer
- [x] "Marcas" fora dos textos visíveis; nome de lista em até duas linhas; `textScaler` do próprio `TabBar`

## Decisões

## Commits

## Notas
