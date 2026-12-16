# 025 — Uso da família por APK direto, sem loja

**Data**: 2026-12-15 · **Status**: aceita

## Contexto
O app é para uso da família do usuário. Não há plano de loja, porque já existem apps como o Letterboxd. As decisões 001 (proxy antes da loja) e 024 (Play App Signing) e parte da Fase 4 supunham a publicação no Play.

O Google passou a exigir a verificação do desenvolvedor para instalar apps no Android. O que a documentação oficial diz (conferido em 2026-12-15):
- a exigência vale desde 30 de setembro de 2026 no Brasil para apps instalados pelas **lojas participantes**. O FAQ diz que ela "ainda não" vale para o APK instalado direto. O guia da conta de distribuição limitada usa um texto mais amplo, que não faz essa ressalva;
- a expansão começa em janeiro de 2027 e chega, ao longo de meses, a **todas as fontes de instalação**. Não há data do Brasil para o APK direto;
- quando valer, o app não registrado só se instala **ou se atualiza** por ADB ou pelo fluxo avançado do aparelho, que pede o modo de desenvolvedor, reinício e um dia de espera;
- a **conta de distribuição limitada** é gratuita, não pede documento e cobre até 50 aparelhos autorizados. Pede verificação em duas etapas e um perfil de pagamentos do Google.

Fontes: [FAQ](https://developer.android.com/developer-verification/guides/faq), [expansão em 2027](https://developer.android.com/blog/posts/android-developer-verification-2027) e [distribuição limitada](https://developer.android.com/developer-verification/guides/limited-distribution).

## Opções consideradas
1. **APK direto, com a conta de distribuição limitada.** Grátis, e cobre a família com folga.
2. **APK direto, sem registro.** Funciona hoje, mas as atualizações param quando a exigência chegar ao APK direto, e o fluxo avançado é ruim para quem tem pouca prática com o celular.
3. **Play Store, em teste fechado.** Atualiza sozinho, mas pede conta paga, ficha e formulários da loja.

## Decisão
Opção 1.

- **Distribuição:** o usuário instala o APK release nos aparelhos da família. O APK nunca vai para o repositório nem para as releases do GitHub, que são públicos (decisão 016).
- **Registro:** o usuário cria a conta de distribuição limitada e registra o pacote com o certificado de release antes da entrega. Como o console autoriza cada aparelho é conferido na hora.
  **Emenda (2026-12-16):** o usuário já tem uma conta de desenvolvedor paga no Play. O [guia do Google](https://developer.android.com/developer-verification/guides/google-play-console) diz que o Play Console também registra apps distribuídos fora da loja, então a conta de distribuição limitada não é criada. O registro é feito na página "Android developer verification", e não criando um app na loja. O teto de 50 aparelhos e a autorização de cada um são da conta limitada, e deixam de valer. A distribuição continua por APK direto.
- **Chave (emenda na 024):** sem o Play App Signing, a chave de upload é a **chave definitiva do app**. Ninguém a repõe. Perdê-la obriga a desinstalar o app em todos os aparelhos e a trocar os SHA no Google. As marcas sincronizadas continuam no Firebase. A cópia do keystore e da senha fora da máquina é condição para a entrega.
- **Proxy do TMDB (emenda na 001):** não entra. O token continua extraível do APK, mas o APK só chega à família. Se o app virar público, a 001 volta a ser revista antes.
- **Prova de rede com conta:** deixa de ser portão e vai para o BACKLOG.
- **O que continua valendo:** regras do Firestore, App Check, consentimento do Crashlytics, política de privacidade e limpeza mensal. O repositório é público, e os dados são de pessoas reais.

## Consequências
- Cada pessoa entra com a própria conta Google e tem a própria Estante. Nada no código muda por isso.
- O app não avisa que há versão nova: cada atualização é instalada à mão, com o número de build do `pubspec.yaml` maior que o anterior.
- Os itens do Play Console saem do plano e voltam só se a loja voltar.
