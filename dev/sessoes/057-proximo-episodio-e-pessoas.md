# Sessão 057 — Próximo episódio e busca por ator ou diretor

**Data**: 2026-12-16 · **Branch**: `feature/057-proximo-episodio-e-pessoas` · **Status**: fechada em 2026-12-16

## Objetivo
Nos Detalhes da série, dizer quando sai o próximo episódio ou se a série acabou. Na Buscar, achar também atores e diretores, e mostrar na página da pessoa o que ela dirigiu.

## Checklist
- [x] Próximo episódio e situação da série no model e no cabeçalho: RED / GREEN
- [x] `/search/person` no repositório de pessoas: RED / GREEN
- [x] Pessoas junto dos resultados da Buscar: RED / GREEN
- [x] O que a pessoa dirigiu ou criou na página dela: RED / GREEN
- [x] Overrides, política 2.4 e Maestro

## Decisões
- Emenda na [027](../decisoes/027-recursos-do-tmdb.md): busca de pessoas no mesmo campo, direção e criação na página da pessoa, próximo episódio nos Detalhes.

## Commits
- `020f424` test: próximo episódio e busca por pessoa (RED)
- `935c0fb` add: próximo episódio e busca por ator ou diretor
- `97c9caf` test: fluxo do Maestro espera a limpeza dos dados
- `3d9e064` test: pessoas junto dos títulos e casos da revisão (RED)
- `e0d294e` fix: pessoas chegam junto dos títulos da busca
- `be07a4c` test: lista de resultados recebe a busca de pessoas

## Notas
- Emulador Api34_Phone: `.maestro/sem-conta.yaml`, com a busca de uma diretora e uma série encerrada, em 1.0x e 1.5x contra o TMDB real.
- A tela preta na abertura do roteiro voltou mesmo com o app fechado antes: o Android atrasa a remoção da tarefa. O roteiro agora limpa os dados, espera e só então abre.
- `code-reviewer`: um bloqueante (a busca de pessoas que falhava não se refazia) e seis importantes, todos corrigidos com teste. As pessoas agora chegam junto dos títulos, que as esperam por até 3 s.
- Cada busca custa dois pedidos ao TMDB em vez de um.
- Política 2.4 continua rascunho, sem publicar.
