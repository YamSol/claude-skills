# GitHub: organização, repositórios, planejamento

Comandos de referência. Substitua `<org>`, `<p>`, `<repo>`. Confira a sintaxe com
`gh <cmd> --help` se o `gh` instalado for de outra versão.

## Organização

A API não cria organizações (só Enterprise). O usuário cria em
`https://github.com/account/organizations/new` (Free). Depois, por API:

```powershell
# Perfil da org
gh api -X PATCH orgs/<org> -f description="..." -f blog="https://<p>.myptr.cc"
# Domínio verificado para GitHub Pages (evita tomada do subdomínio). O GitHub mostra o
# registro TXT; crie-o no Cloudflare (ver dominio-hospedagem.md) e confirme na UI:
#   https://github.com/organizations/<org>/settings/pages
# Secrets da org, visíveis para todos os repositórios (o usuário digita o valor):
gh secret set CLOUDFLARE_API_TOKEN --org <org> --visibility all
gh variable set CLOUDFLARE_ACCOUNT_ID --org <org> --visibility all --body <id>
```

## Repositórios

```powershell
gh repo create <org>/<p>       --public --description "..." --license MIT --add-readme
gh repo create <org>/docs      --public --description "Documentação de <p>"
gh repo create <org>/.github   --public --description "Perfil e padrões da organização"
```

`<org>/.github` leva `profile/README.md` (página da org), `SECURITY.md`,
`CONTRIBUTING.md`, `ISSUE_TEMPLATE/` e `PULL_REQUEST_TEMPLATE.md` padrão para todos os
repositórios, e workflows reutilizáveis em `.github/workflows/` se forem compartilhados.

Configuração de cada repositório:

```powershell
gh repo edit <org>/<repo> --enable-squash-merge --enable-merge-commit=false `
  --enable-rebase-merge=false --delete-branch-on-merge --enable-auto-merge `
  --enable-wiki=false --homepage https://<p>.myptr.cc
# Segurança
gh api -X PUT repos/<org>/<repo>/vulnerability-alerts
gh api -X PUT repos/<org>/<repo>/automated-security-fixes
gh api -X PUT repos/<org>/<repo>/private-vulnerability-reporting
'{"security_and_analysis":{"secret_scanning":{"status":"enabled"},"secret_scanning_push_protection":{"status":"enabled"}}}' |
  gh api -X PATCH repos/<org>/<repo> --input -
```

## Labels

`templates/github/labels.json` tem o conjunto padrão. Aplicar (remove os padrão do GitHub
que não estiverem na lista só se o usuário quiser; `--force` atualiza os existentes):

```powershell
$labels = Get-Content <skill>/templates/github/labels.json | ConvertFrom-Json
foreach ($l in $labels) { gh label create $l.name --color $l.color --description $l.description --force -R <org>/<repo> }
```

## Ruleset da main

```powershell
@'
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "required_linear_history" },
    { "type": "pull_request", "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": true } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": true,
        "required_status_checks": [ { "context": "ci" }, { "context": "security" } ] } }
  ]
}
'@ | gh api -X POST repos/<org>/<repo>/rulesets --input -
```

Com uma pessoa só, `required_approving_review_count` fica 0 (senão ninguém mescla). Os
nomes em `required_status_checks` devem ser os nomes dos **jobs** agregadores dos
workflows; crie o ruleset depois do primeiro run, para que os checks existam.

## Ambientes

```powershell
# staging: só a main publica
'{"deployment_branch_policy":{"protected_branches":true,"custom_branch_policies":false}}' |
  gh api -X PUT repos/<org>/<p>/environments/staging --input -
# production: só tags v*, com aprovação do usuário (id numérico: gh api user --jq .id)
@"
{"reviewers":[{"type":"User","id":<user-id>}],
 "deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}
"@ | gh api -X PUT repos/<org>/<p>/environments/production --input -
gh api -X POST repos/<org>/<p>/environments/production/deployment-branch-policies -f name='v*' -f type=tag
```

Secrets e variáveis por ambiente: `gh secret set NOME --env production -R <org>/<p>`.

## Marcos, épicos, issues

```powershell
gh api repos/<org>/<p>/milestones -f title="v0.1 Fundação" -f description="..."
gh issue create -R <org>/<p> --title "Épico: ..." --label "type:epic" --milestone "v0.1 Fundação" --body-file epico.md
gh issue create -R <org>/<p> --title "..." --label "type:feature,area:core,priority:P1" --milestone "..." --body-file issue.md
# Sub-issue: usa o id interno da issue filha, não o número
$child = gh api repos/<org>/<p>/issues/<n-filha> --jq .id
gh api -X POST repos/<org>/<p>/issues/<n-pai>/sub_issues -F sub_issue_id=$child
```

Corpo de cada história: contexto, o que fazer, critérios de aceite em checklist,
requisitos atendidos (RF-xx, RNF-xx), links para ADR e design. Use os templates em
`templates/github/ISSUE_TEMPLATE/`. Crie as issues a partir de um arquivo de plano
(markdown ou JSON) com um laço, não à mão uma por uma, e guarde o mapa título → número.

## Project v2 (kanban)

Requer o escopo `project` no `gh`.

```powershell
gh project create --owner <org> --title "<Projeto> Roadmap" --format json   # anote "number"
gh project link <num> --owner <org> --repo <org>/<p>
gh project link <num> --owner <org> --repo <org>/docs
gh project field-create <num> --owner <org> --name "Prioridade" --data-type SINGLE_SELECT --single-select-options "P0,P1,P2,P3"
gh project field-create <num> --owner <org> --name "Tamanho" --data-type SINGLE_SELECT --single-select-options "XS,S,M,L,XL"
gh project field-create <num> --owner <org> --name "Iteração" --data-type ITERATION
# adicionar todas as issues
gh issue list -R <org>/<p> --state all --limit 500 --json url --jq '.[].url' |
  ForEach-Object { gh project item-add <num> --owner <org> --url $_ }
```

Opções do campo **Status** (Backlog, Pronto, Em andamento, Em revisão, Feito): edite por
GraphQL (`updateProjectV2Field` com `singleSelectOptions`) ou na UI. Para mudar o status
de um item: `gh project item-edit --id <item> --field-id <campo> --project-id <proj> --single-select-option-id <opção>`
(ids via `gh project field-list` e `gh project item-list --format json`).

A API **não** cria visões nem liga os workflows internos do projeto. Faça pelo navegador
embutido (se o usuário estiver logado no GitHub lá) ou peça ao usuário, em
`https://github.com/orgs/<org>/projects/<num>`:

- Visão **Board** agrupada por Status; visão **Tabela** com Prioridade e Tamanho; visão
  **Roadmap** por Marco.
- Workflows: *Auto-add* (repositório `<p>`, filtro `is:issue,pr is:open`), *Item closed* →
  Feito, *Pull request merged* → Feito, *Item reopened* → Backlog.

Mantenha o kanban vivo durante a implementação: card para "Em andamento" ao começar,
"Em revisão" ao abrir PR; os workflows fecham o resto.
