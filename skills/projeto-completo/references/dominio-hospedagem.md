# Domínio e hospedagem

Domínio do usuário: `myptr.cc`, zona no Cloudflare (mesma conta dos Workers).
Cada projeto vive em `<p>.myptr.cc` e seus subdomínios.

## Qual hospedagem para cada coisa

| Peça | Primeira opção | Quando trocar |
|---|---|---|
| Site/app estático (SPA, PWA) | **Cloudflare Workers com static assets** (sem script), dois Workers: `<p>` e `<p>-staging`, previews por PR com `wrangler preview` | Cloudflare Pages se o token tiver Pages e o usuário preferir |
| Documentação | **GitHub Pages** do repositório `<org>/docs`, via Actions | Workers com assets se precisar de previews por PR ou de cabeçalhos próprios |

Por que não GitHub Pages para o app: não permite cabeçalhos HTTP próprios (sem CSP, HSTS,
`noindex` em staging), tem um site só por repositório (sem staging) e não tem previews.
Para docs públicas e estáticas, essas limitações não pesam.
| Backend/API | Compare em ADR: **Supabase** (Postgres + Auth + Storage + Edge Functions, conector disponível), **Vercel** (funções junto do app, conector disponível), **Cloudflare Workers** (borda, D1/R2/KV) | Netlify Functions |
| Banco relacional | **Supabase Postgres** (projeto de produção + branch ou projeto de staging) | D1 se o backend for todo em Workers |
| Auth | **Supabase Auth** | |
| Arquivos/blobs | **R2** (um bucket por ambiente) | |
| Chave-valor, cache, sessões | **KV** | |

Regra: o backend é projetado junto com a web (contas, nuvem, sincronização, API). Se o
produto funcionar sem servidor e a conclusão for não ter backend, mostre ao usuário o que
se perde e deixe-o decidir; não decida sozinho. Prefira GitHub Pages para o que for
estático e simples, como o usuário pediu.

Domínio próprio em Vercel ou Netlify: CNAME **DNS only** (nuvem cinza) apontando para o
alvo que a plataforma indicar (`cname.vercel-dns.com`, `<site>.netlify.app`); a
plataforma emite o certificado, em qualquer profundidade de subdomínio. Supabase usa a
URL própria do projeto (domínio customizado é pago).

## Certificados: o detalhe que quebra subdomínio fundo

O certificado universal grátis do Cloudflare cobre `myptr.cc` e `*.myptr.cc` (um nível).
Um registro **proxied** (nuvem laranja) comum em `staging.<p>.myptr.cc` ou
`docs.<p>.myptr.cc` (dois níveis) dá erro de TLS, a menos que se pague o Advanced
Certificate Manager. Formas grátis que funcionam em qualquer profundidade:

- **Cloudflare Pages, domínio personalizado** adicionado ao projeto Pages: a Cloudflare
  emite um certificado para aquele nome.
- **Workers, Custom Domain** (`custom_domain = true` na rota): também emite certificado
  para o nome.
- **GitHub Pages** com CNAME **DNS only** (nuvem cinza): o GitHub emite Let's Encrypt.

Wildcard `*.<p>.myptr.cc` proxied, por isso, precisa de certificado pago. Só use se o
produto exigir subdomínio por usuário ou tenant, e informe o custo antes. Depois de criar
cada domínio, abra a URL com `https://` e confirme o certificado antes de seguir.

## API do Cloudflare (DNS)

Com `CLOUDFLARE_API_TOKEN` no ambiente (o usuário exporta; nunca no chat):

```powershell
$h = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN"; "Content-Type" = "application/json" }
$zone = (Invoke-RestMethod "https://api.cloudflare.com/client/v4/zones?name=myptr.cc" -Headers $h).result[0].id
# listar o que já existe em <p> antes de criar (não sobrescrever nada de outro projeto)
(Invoke-RestMethod "https://api.cloudflare.com/client/v4/zones/$zone/dns_records?name.contains=<p>.myptr.cc" -Headers $h).result |
  Select-Object type,name,content,proxied
# criar CNAME (GitHub Pages: proxied false)
$body = @{ type="CNAME"; name="docs.<p>.myptr.cc"; content="<org>.github.io"; proxied=$false; ttl=1; comment="<p> docs" } | ConvertTo-Json
Invoke-RestMethod "https://api.cloudflare.com/client/v4/zones/$zone/dns_records" -Method Post -Headers $h -Body $body
```

Ponha `comment` com o slug do projeto em todo registro criado: facilita auditar e remover.

## Workers com static assets (app estático, padrão)

Um Worker só de assets (sem `main`), configurado em `wrangler.jsonc`, com ambientes:

```jsonc
{
  "name": "<p>",
  "compatibility_date": "<data de hoje>",
  "assets": { "directory": "./dist", "not_found_handling": "single-page-application" },
  "workers_dev": false,
  "preview_urls": true,
  "routes": [{ "pattern": "<p>.myptr.cc", "custom_domain": true }],
  "env": {
    "staging": {
      "name": "<p>-staging",
      "routes": [{ "pattern": "staging.<p>.myptr.cc", "custom_domain": true }]
    }
  }
}
```

- Deploy: `npx wrangler deploy --env staging` (main) e `npx wrangler deploy` (release).
- Preview por PR: `npx wrangler preview --env staging --name pr-<n> --json` (URL em
  `.preview.urls[0]`); exige o subdomínio `workers.dev` da conta ativo.
- `_headers` na pasta de assets define CSP, HSTS e `X-Robots-Tag: noindex` (staging:
  gere o arquivo no build conforme o ambiente).
- Custom domain cria o DNS e o certificado sozinho; o token precisa de Workers Scripts
  Edit (conta) e Workers Routes Edit + DNS Edit (zona).

## Cloudflare Pages (alternativa)

Dois projetos, deploy direto do CI (Direct Upload), sem integração Git do Cloudflare, para
que o GitHub Actions controle quando publicar:

```powershell
npx wrangler pages project create <p>          --production-branch main
npx wrangler pages project create <p>-staging  --production-branch main
# no CI: npx wrangler pages deploy dist --project-name <p>-staging --branch main
#        npx wrangler pages deploy dist --project-name <p>-staging --branch pr-<n>   (preview)
```

Domínio personalizado (cria o CNAME sozinho quando a zona é da mesma conta; se não criar,
crie `CNAME <nome> -> <projeto>.pages.dev` proxied):

```powershell
$acct = $env:CLOUDFLARE_ACCOUNT_ID
Invoke-RestMethod "https://api.cloudflare.com/client/v4/accounts/$acct/pages/projects/<p>/domains" -Method Post -Headers $h -Body '{"name":"<p>.myptr.cc"}'
Invoke-RestMethod "https://api.cloudflare.com/client/v4/accounts/$acct/pages/projects/<p>-staging/domains" -Method Post -Headers $h -Body '{"name":"staging.<p>.myptr.cc"}'
```

Staging não deve ser indexado: `X-Robots-Tag: noindex` no `_headers` do build de staging.
Cabeçalhos de segurança no `_headers` de ambos (CSP estrita, `X-Content-Type-Options`,
`Referrer-Policy`, `Permissions-Policy`, `Strict-Transport-Security`).

## GitHub Pages (documentação)

```powershell
gh api -X POST repos/<org>/docs/pages -f build_type=workflow
# depois do CNAME criado no Cloudflare:
gh api -X PUT repos/<org>/docs/pages -f cname=docs.<p>.myptr.cc
# quando o certificado sair (alguns minutos):
gh api -X PUT repos/<org>/docs/pages -F https_enforced=true
```

Antes, verifique o domínio na org (registro TXT `_github-pages-challenge-<org>.<p>.myptr.cc`
mostrado em `https://github.com/organizations/<org>/settings/pages`), para que ninguém mais
publique Pages nesse nome.

Gerador do site de docs: prefira Astro Starlight (busca, i18n, Mermaid por plugin) ou
MkDocs Material. Registre a escolha em ADR. Conteúdo: guia de uso, formatos, arquitetura e
ADRs (vindos da fase 2), referência de API, contribuição, changelog.

## Workers (backend)

`wrangler.toml` com ambientes separados e domínios próprios:

```toml
name = "<p>-api"
main = "src/index.ts"
compatibility_date = "<data de hoje>"

[env.staging]
name = "<p>-api-staging"
routes = [{ pattern = "api.staging.<p>.myptr.cc", custom_domain = true }]
# [[env.staging.d1_databases]] binding = "DB", database_name = "<p>-staging", database_id = "..."

[env.production]
name = "<p>-api"
routes = [{ pattern = "api.<p>.myptr.cc", custom_domain = true }]
```

Recursos de dados criados uma vez por ambiente (`wrangler d1 create <p>-staging`, etc.);
migrações aplicadas pelo CD (`wrangler d1 migrations apply --env staging --remote`).
CORS restrito às origens do próprio projeto. Rate limiting nas rotas públicas.
