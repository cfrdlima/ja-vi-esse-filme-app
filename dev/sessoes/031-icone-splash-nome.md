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
- [ ] RED/GREEN: launcher com "Já vi este filme ?" (`manifest_test.dart`, `android:label`)
- [ ] RED/GREEN: `appName` do ARB com o nome novo (teste da tela Sobre)
- [ ] RED/GREEN: o `MaterialApp` publica o `appName` como título (`onGenerateTitle`, tela de recentes)
- [ ] Documentos com o nome novo (README, `CLAUDE.md`, `MASTER.md`, política, página de exclusão)

### Ícone
- [ ] RED/GREEN: ícone adaptativo (`mipmap-anydpi-v26`) com foreground vetorial e background `#F1F1F4`
- [ ] RED/GREEN: PNGs legados (mdpi a xxxhdpi) rasterizados do SVG, no tamanho de cada densidade, para a API 24 e 25

### Splash
- [ ] RED/GREEN: `launch_background` com o fundo claro e o sofá no centro, nos temas claro e escuro do sistema
- [ ] RED/GREEN: `values-v31` e `values-night-v31` com `windowSplashScreenBackground` e `windowSplashScreenAnimatedIcon`
- [ ] `NormalTheme` com o fundo do app (`#0F0F23`), para não piscar branco ou preto entre o splash e o primeiro quadro

### Fechamento
- [ ] Verificação no emulador: launcher, ícone temático, splash a frio e tela de recentes
- [ ] `flutter analyze` limpo e `flutter test` verde
- [ ] `MASTER.md` com a seção da marca, `PLANO.md` e BACKLOG (marca da tela de consentimento OAuth, passo do usuário no console)
- [ ] `/revisar`

## Decisões
- [021 — Nome "Já vi este filme ?" e ícone do sofá, feitos sem dependência](../decisoes/021-nome-e-icone-do-app.md)

## Commits

## Notas
- Sem `flutter_launcher_icons` nem `flutter_native_splash`: os recursos são feitos à mão (`rsvg-convert`/`magick` na máquina), conforme confirmado na abertura.
