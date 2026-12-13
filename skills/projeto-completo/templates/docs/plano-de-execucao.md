# Plano de execução: <Projeto>

Tudo o que será criado ou publicado fora desta máquina. Aprovado de uma vez pelo usuário
antes da fase 3; o que não estiver aqui precisa de nova aprovação.

## GitHub

| Item | Nome | Visibilidade |
|---|---|---|
| Organização (o usuário cria) | `<org>` | |
| Repositório | `<org>/<p>` | público |
| Repositório | `<org>/docs` | público |
| Repositório | `<org>/.github` | público |
| Project v2 | `<Projeto> Roadmap` | público |
| Secrets da org | `CLOUDFLARE_API_TOKEN` (o usuário digita), variável `CLOUDFLARE_ACCOUNT_ID` | |

## Cloudflare (zona myptr.cc)

| Registro ou recurso | Tipo | Destino | Proxy |
|---|---|---|---|
| `<p>.myptr.cc` | Workers custom domain | Worker `<p>` | sim |
| `staging.<p>.myptr.cc` | Workers custom domain | Worker `<p>-staging` | sim |
| `docs.<p>.myptr.cc` | CNAME | `<org>.github.io` | não |
| `_github-pages-challenge-<org>.<p>.myptr.cc` | TXT | valor do GitHub | não |
| (backend, se houver) `api.<p>.myptr.cc`, `api.staging.<p>.myptr.cc` | Workers custom domain | Worker | sim |

## Deploys

- Staging: automático a cada merge na `main`.
- Produção: a cada release `vX.Y.Z`, com aprovação no ambiente `production`
  (ou: aprovação desta lista vale para releases dos marcos abaixo).

## Marcos

| Marco | Conteúdo | Critério de pronto |
|---|---|---|
| v0.1 Fundação | repos, CI/CD, staging, produção "em breve", docs no ar | pipeline verde de ponta a ponta |

## Custos

Esperado: zero (GitHub Free, Cloudflare Free). Itens pagos, se houver:

## Não incluído

O que ficou de fora e precisará de nova aprovação.
