# CI, CD e segurança

Modelos em `templates/workflows/`. Copie para `.github/workflows/` do repositório,
troque os placeholders `<p>` e os comandos (`pnpm lint`, `pnpm test`...) pelos do projeto,
e **confira as versões** das ações (`gh api repos/actions/checkout/releases/latest --jq .tag_name`).
Depois que funcionar, fixe as ações de terceiros por SHA de commit; o Dependabot mantém.

## Fluxo

```
PR aberto ──► ci (lint, tipos, testes, build, e2e)
          ├─► security (CodeQL, dependency review, audit, gitleaks, Semgrep)
          └─► preview (Workers preview, URL comentada no PR)
merge main ─► ci + security ─► deploy staging (app, API, migrações) ─► smoke test staging
          └─► release-please abre/atualiza o PR de release
release vX.Y.Z publicada ─► deploy production (ambiente com aprovação) ─► smoke test produção
semanal ───► security completo + varredura de cabeçalhos/ZAP em staging
```

Jobs agregadores com nome fixo (`ci`, `security`) são os checks obrigatórios do ruleset;
assim os jobs internos podem mudar sem mexer no ruleset.

## Arquivos

| Modelo | Para |
|---|---|
| `ci.yml` | lint, tipos, testes com cobertura, build, e2e (Playwright) |
| `security.yml` | CodeQL, dependency review, audit, gitleaks, Semgrep; também semanal |
| `deploy.yml` | preview em PR, staging na main, produção na release |
| `release.yml` | release-please: versão semântica e CHANGELOG a partir de Conventional Commits |
| `docs.yml` | build e publicação do site de docs no GitHub Pages (repositório `docs`) |
| `dependabot.yml` | atualizações semanais de npm e GitHub Actions, agrupadas |

## Gates de segurança

- **Código:** CodeQL (`security-extended`), Semgrep (`p/default`, `--metrics=off`).
- **Dependências:** dependency review bloqueia PR que adiciona dependência com
  vulnerabilidade alta ou licença fora da lista; `pnpm audit --audit-level high`;
  Dependabot alerts e updates.
- **Segredos:** push protection do GitHub e gitleaks (por container; a action oficial
  exige licença em organizações).
- **Supply chain:** ações fixadas por SHA; `permissions:` mínimas em cada workflow
  (padrão `contents: read`); `pnpm install --frozen-lockfile`; OpenSSF Scorecard
  semanal opcional.
- **Em execução:** cabeçalhos de segurança conferidos após deploy (`curl -I` no smoke test);
  ZAP baseline semanal contra staging (só staging, nunca produção sem o usuário pedir).
- **Dados:** validação de entrada por esquema em toda fronteira (upload, API); limites de
  tamanho; sem `eval`/`innerHTML` com dados do usuário.

## Ambientes e secrets

| Ambiente | Dispara | Secrets/variáveis |
|---|---|---|
| `staging` | push na `main` | `CLOUDFLARE_API_TOKEN` (org), `CLOUDFLARE_ACCOUNT_ID` (org) |
| `production` | release publicada (tag `v*`), aprovação do usuário | os mesmos; separe se o usuário quiser tokens distintos |

O token Cloudflare do CI deve ter só as permissões usadas (Workers, D1/R2/KV); o de
DNS fica com o usuário, fora do CI.

## Conventional Commits

`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `test:`, `ci:`, `build:`, `perf:`;
`feat!:` ou rodapé `BREAKING CHANGE:` para versão maior. O título do PR (squash) é o
commit final: valide o título no CI (`amannn/action-semantic-pull-request`).
Sem `Co-Authored-By` de IA, nunca.
