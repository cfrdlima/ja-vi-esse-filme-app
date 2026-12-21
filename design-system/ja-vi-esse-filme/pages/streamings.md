# Override — Meus streamings

> Vale para a escolha dos serviços (sessão 056, decisão 028). O que não está aqui segue o `MASTER.md`.

- **Entradas:** "Meus streamings" no Perfil, antes do "Sobre o app", o chip da grade da Buscar e do sorteio, quando nada foi escolhido ainda, e o botão "Trocar serviços" depois do chip, sempre que há serviço escolhido (sessão 065).
- No alto, uma frase diz o que marcar e para que serve.
- Cada serviço é um `CheckboxListTile` com o logo, e a linha inteira é o alvo. Marcar já guarda: não há "Salvar".
- O botão "Pronto" fica sempre à vista, embaixo. Ele só volta, mas diz a quem tem pouca prática que acabou.
- A ordem é a do TMDB e não muda quando a pessoa marca, para a linha não fugir do dedo.
- No fim da lista, o crédito ao JustWatch.
- **Estados:** skeleton de linhas; erro com "Tentar de novo"; vazio com "Tentar de novo"; e, se o aparelho não guardar, a marca volta e um aviso embaixo diz "Não foi possível salvar a sua escolha.".
