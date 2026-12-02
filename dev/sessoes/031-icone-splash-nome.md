# Sessão 031 — Fase 4: ícone, splash e nome do app

**Data**: 2026-12-01 · **Branch**: `feature/031-icone-splash-nome` · **Status**: aberta

## Objetivo
Dar ao app a identidade da versão web no Android: nome "Já vi este filme ?" (launcher e tela de recentes), ícone adaptativo com um sofá original (PNGs legados para a API 24 e 25) e splash claro com o sofá (com a API de splash do Android 12). Recursos feitos à mão, sem dependência nova (decisão 021).

## Checklist
### Preparação
- [x] Consultar a `ui-ux-pro-max` (stack Flutter) sobre ícone e splash. **Feito:** nenhum resultado no banco para ícone ou splash; fallback nas regras do ícone adaptativo do Android (canvas de 108, círculo seguro de 66)
- [x] Desenho original do ícone em SVG versionado, aprovado pelo usuário antes de gerar os PNGs. **Feito:** o usuário recusou o quadro de filme e pediu o sofá da web; o `sofa.png` tem licença desconhecida, então o sofá foi redesenhado do zero (`marca/icone.svg`), aprovado na segunda versão
- [x] Decisão 021: nome, ícone, splash claro, sem dependência e sem camada monocromática

### Nome (RED/GREEN/REFACTOR)
- [x] RED/GREEN: launcher com "Já vi este filme ?" (`manifest_test.dart`, `android:label`)
- [x] RED/GREEN: `appName` do ARB com o nome novo (teste da tela Sobre, agora com o texto literal no lugar de `l10n.appName`)
- [x] RED/GREEN: o `MaterialApp` publica o `appName` como título (`onGenerateTitle`, tela de recentes)
- [x] Documentos com o nome novo (README, `CLAUDE.md`, `MASTER.md`, `DESIGN.md`, `pages/sobre.md`, política, página de exclusão e checklist de prontidão). Os logs e as decisões antigas ficam como estão

### Ícone
- [x] RED/GREEN: ícone adaptativo (`mipmap-anydpi-v26`) com foreground vetorial e background `#F1F1F4` (`launcher_icon_test.dart`). O vetor, convertido de volta em SVG, rende igual ao `marca/icone.svg` (0 pixels diferentes)
- [x] RED/GREEN: PNGs legados (mdpi a xxxhdpi) rasterizados do SVG, no tamanho de cada densidade, para a API 24 e 25. A primeira geração saiu com o canto preto opaco (o PNG do `rsvg-convert` sem canal alfa no `DstIn`); ganhou teste do canto transparente, validado por mutação

### Splash
- [x] RED/GREEN: `launch_background` com o fundo claro e o sofá no centro (288dp, o tamanho do ícone do splash do Android 12), num só `drawable/` depois do `/revisar` (`splash_test.dart`)
- [x] RED/GREEN: `values-v31` e `values-night-v31` com `windowSplashScreenBackground` e `windowSplashScreenAnimatedIcon` (o modo noturno pesa mais que a API na escolha do recurso, então as duas pastas são necessárias)
- [x] `NormalTheme` com o fundo do app (`#0F0F23`), para não piscar branco ou preto entre o splash e o primeiro quadro

### Fechamento
- [x] Verificação no emulador: launcher, splash a frio e tela de recentes. **Feito no `Small_Phone` (Android 16, API 36)**, com um APK `--profile` x64, porque o `/data` do emulador estava cheio (448 MB livres) e o debug (219 MB, depois 147 MB só x64) não instalava; o `pm trim-caches` não liberou nada. Splash a frio gravado com `screenrecord`: sofá no centro do fundo claro e fade para a Descobrir. Gaveta de apps: sofá na máscara circular e o nome cortado em "Já vi este ...". Recentes: o Pixel Launcher mostra o ícone, não o título. **Não conferidos:** o ícone legado e o `launch_background` na API 24 e 25 (sem emulador dessa versão)
- [x] `flutter analyze` limpo e `flutter test` verde. **Feito:** `No issues found!` e `+2038: All tests passed!` antes da verificação no emulador
- [x] `MASTER.md` com a seção da marca (§10) e BACKLOG (o `PLANO.md` fica para o `/fechar-sessao`) (marca da tela de consentimento OAuth, passo do usuário no console)
- [ ] `/revisar`

### Achados do `/revisar` (aceitos pelo usuário)
- [ ] Página de exclusão: o assunto do e-mail vira recomendação, e pedidos com outro assunto ou com o nome antigo também são atendidos (`docs/EXCLUSAO-DA-CONTA.md:35`)
- [ ] BACKLOG: o nome na ficha do Play e o build renomeado só saem junto com a republicação da página de exclusão
- [ ] Teste: as cores do Android (`app_background`, contorno e dourado do sofá) iguais às do tema (`AppColors`)
- [ ] Conferir o splash com o sistema no modo escuro (barra de status sobre o fundo claro) e, se precisar, `windowLightStatusBar` no `values-night-v31`
- [ ] Um só `launch_background.xml` (o `drawable/` nunca é usado com o minSdk 24) e um só caso de teste
- [ ] Teste do sofá no splash conferindo os 288dp
- [ ] `_style` do `splash_test` com mensagem clara quando o estilo some
- [ ] `addTearDown(image.dispose)` no `decode` do `launcher_icon_test`
- [ ] `android:label` comparado com o `appName` do ARB no `manifest_test`, e o teste do Sobre de volta ao `l10n.appName`
- [ ] Título do `checklist-prontidao.md` com o nome novo e o nome do iOS (`Info.plist`) no BACKLOG
- [ ] BACKLOG: nome da tela de consentimento OAuth trocado junto com o release que muda o `label`, idêntico (achado 11)

## Decisões
- [021 — Nome "Já vi este filme ?" e ícone do sofá, feitos sem dependência](../decisoes/021-nome-e-icone-do-app.md)

## Commits

## Notas
- Sem `flutter_launcher_icons` nem `flutter_native_splash`: os recursos são feitos à mão (`rsvg-convert`/`magick` na máquina), conforme confirmado na abertura.
