# 021 — Nome "Já vi este filme ?" e ícone do sofá, feitos sem dependência

**Data**: 2026-12-01 · **Status**: aceita

## Contexto
A Fase 4 pede ícone, splash e nome do app. Hoje o app usa o ícone padrão do Flutter, o splash branco (claro) ou preto (escuro) do template e o nome "Já Vi Esse Filme" no manifest e no ARB. O `MaterialApp` não tem título, então a tela de recentes não mostra nome.

A versão web (`cfrdlima/Ja-vi-esse-filme`) usa outro nome, "Já vi este filme ?", e um sofá dourado com contorno escuro (`movies-app/src/app/assets/sofa.png`) sobre fundo claro. O usuário quer a identidade da web no app. A origem e a licença do `sofa.png` são desconhecidas. O arquivo entrou num commit de 2024-08-02, sem crédito, e o ícone de uma loja é uma marca.

## Opções consideradas
1. **Copiar o `sofa.png` da web.** Mantém o visual idêntico, mas a licença é desconhecida e pode proibir o uso como logo.
2. **Desenhar um sofá original em SVG com a mesma ideia.** Licença limpa e vetor nítido em qualquer tamanho. O visual fica parecido, mas não idêntico.
3. **Um ícone novo, sem relação com a web** (quadro de filme com check, proposto na sessão). O usuário preferiu manter a identidade da web.

Para gerar os recursos, o `flutter_launcher_icons` e o `flutter_native_splash` foram considerados. Eles poupam trabalho, mas são dependências fora da lista do `CLAUDE.md` para um trabalho feito uma vez só.

## Decisão
- **Nome:** "Já vi este filme ?", com o espaço antes do "?" (escolha do usuário, igual à web), no `android:label`, no `appName` do ARB e no título do `MaterialApp` (tela de recentes).
- **Ícone:** opção 2. Sofá original desenhado na sessão 031, com estas cores:
  - sofá no dourado do app (`#CA8A04`);
  - contorno no fundo do app (`#0F0F23`);
  - fundo claro `#F1F1F4`, como na web.

  A fonte é `design-system/ja-vi-esse-filme/marca/icone.svg`, num canvas de 108 do ícone adaptativo, com o desenho dentro do círculo seguro de 66.
- **Splash:** o mesmo sofá no centro sobre o fundo claro, no `launch_background` (API 24 a 30) e na API de splash do Android 12 (`values-v31`).
- **Sem dependência nova.** O ícone adaptativo é um vetor escrito à mão (`ic_launcher_foreground.xml`). Os PNGs legados da API 24 e 25 são rasterizados do SVG com `rsvg-convert` e ImageMagick.
- **Sem camada monocromática** (ícone temático do Android 13). O desenho preenchido vira um borrão de uma cor só, e o contorno sozinho mostra as linhas que as partes da frente escondem. Sem a camada, o launcher mostra o ícone colorido.

## Consequências
- Mudar o desenho exige mudar o SVG, o vetor do Android e os PNGs juntos. O `test/android/` confere que os recursos existem e que o manifest aponta para eles, mas não compara os desenhos.
- O nome com 18 caracteres pode ser cortado ou quebrar em duas linhas em alguns launchers.
- Os documentos com o nome antigo passam a usar o novo: README, política, página de exclusão e `MASTER.md`. A página de exclusão e a política publicadas no Pages só mudam na próxima publicação. O assunto do e-mail de exclusão muda junto, e o atendimento aceita os dois.
- A tela de consentimento OAuth no Google Cloud pode ganhar o ícone e o nome novos (passo do usuário no console, no BACKLOG).
