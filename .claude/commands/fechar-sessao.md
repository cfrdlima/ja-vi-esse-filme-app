---
description: Fecha a sessão atual (só com tudo verde) e integra na main por PR, sem perguntar
---
Feche a sessão aberta e integre a branch na `main`, do começo ao fim, **sem pedir confirmação**. Rodar este comando já é o ok do usuário para enviar a branch, abrir o PR, fazer o merge e apagar a branch da sessão. Só pare nos casos marcados com **PARE**.

1. Encontre o log com **Status: aberta** em `dev/sessoes/`. Se não houver, **PARE** e avise.
2. Rode, nesta ordem, e **cole as saídas resumidas**:
   - `dart format --output=none --set-exit-if-changed lib/ test/`
   - `flutter pub get --enforce-lockfile`, e depois `git status --porcelain -- lib/l10n` vazio
   - `flutter analyze --fatal-infos`
   - `flutter test`
   - regras do Firestore: `(cd firestore && npm ci --ignore-scripts && npm test)`, com o JDK 21 no `JAVA_HOME` e no começo do `PATH`
   - `gitleaks git --redact --no-banner .`

   São as mesmas checagens do `.github/workflows/ci.yml`; se ele mudar, siga o que ele diz.
3. **PARE se qualquer uma falhar**, ou não puder rodar: não feche, mostre o erro e proponha a correção.
4. Se a sessão tocou auth, storage, rede ou `env/`, confirme que `/revisar` foi rodado; se não, rode o subagente `security-auditor` agora. **PARE** se houver achado bloqueante sem tratar.
5. Atualize o log da sessão: marque o checklist, preencha **Commits** (`git log main..HEAD --oneline`), **Decisões** (links para `dev/decisoes/`), **Notas** (o que ficou pendente) e mude para **Status: fechada**.
6. Em `dev/PLANO.md`: marque `[x]` os itens concluídos e reescreva a seção "Última sessão" (número, título, resumo de 2 linhas, próximo passo sugerido).
7. Ideias que surgiram e não entram no plano vão para `dev/BACKLOG.md`.
8. Commit `docs: fecha sessão NNN`.
9. Integre. A `main` tem um ruleset que recusa push direto, então é sempre por PR:
   - Confira que a branch é a da sessão (nunca a `main`) e que não sobrou nada sem commit. **PARE** se houver alteração que não seja da sessão.
   - `git push -u origin <branch>`, sem `--force`.
   - `gh pr create --base main` com o resumo da sessão, as checagens e as pendências, ou `gh pr ready` se o PR estiver em draft.
   - Olhe os checks com `gh pr checks`:
     - **rodando:** espere com `gh pr checks --watch`;
     - **falhou de verdade** (o job rodou e deu erro): **PARE** e mostre o erro;
     - **não iniciou** por causa do bloqueio de billing do GitHub Actions: valem as checagens locais do passo 2. Diga isso no PR e no resumo final.
   - `gh pr merge --merge --delete-branch` (commit de merge; apaga a branch remota e a local). **PARE** se houver conflito ou se o GitHub recusar o merge: não use `--admin` nem mexa no ruleset.
   - `git switch main && git pull --ff-only && git fetch --prune`, e confira que a branch saiu do GitHub e daqui.
10. Termine com um resumo curto: link do PR, resultado das checagens, o que ficou pendente e a próxima sessão.
