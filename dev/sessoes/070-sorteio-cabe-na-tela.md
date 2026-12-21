# Sessão 070 — O sorteado cabe inteiro na tela

**Data**: 2026-12-21 · **Branch**: `feature/070-sorteio-cabe-na-tela` · **Status**: fechada em 2026-12-21

## Objetivo
Na 0.4.1, com os filtros abertos, o ano e a nota do sorteado ficavam cortados pelo rodapé (captura do usuário, 412 × 893dp). Diminuir o seletor Filmes | Séries para o sorteado aparecer inteiro.

## Checklist
- [x] RED/GREEN: com todos os filtros, o título, o ano e a nota cabem sem rolar, com três e com quatro linhas de filtros
- [x] Seletor compacto de 48dp só no sorteio, menos espaço em volta e pôster de 150dp
- [x] Checagens, emulador e APK 0.4.2

## Decisões
Nenhuma.

## Commits
- `3fc753b` fix: sorteado cabe inteiro na tela com os filtros abertos
- `0dcb873` chore: versão 0.4.2

## Notas
- **Checagens:** analyze sem issues, 3099 testes, 456 das regras, gitleaks limpo. No emulador, a 0.4.2 release entrou por cima da 0.4.1 e passou no `.maestro/sem-conta.yaml`, sem crash.
- **Limite:** com quatro linhas de filtros sobram 6dp no celular do usuário. Um título de duas linhas, ou uma barra de status mais alta, volta a pedir rolagem nesse caso.
- **APK:** 0.4.2 (versionCode 6), mesmo certificado, SHA-256 `7b275a28f5ec431774252962209a5ff95e74e8910df73228d68f60e14fbd6782`, fora do repositório.
- **Sem `/revisar`:** só medidas de layout mudaram.
