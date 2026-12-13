# Arquitetura: <Projeto>

## Contexto (C4 nível 1)

```mermaid
C4Context
  Person(user, "Usuário")
  System(sys, "<Projeto>")
  System_Ext(ext, "Sistema externo")
  Rel(user, sys, "usa")
```

## Contêineres (C4 nível 2)

```mermaid
C4Container
  Person(user, "Usuário")
  Container(web, "App web", "TypeScript, SPA/PWA", "Cloudflare Workers (assets)")
  Rel(user, web, "HTTPS")
```

## Componentes principais

| Componente | Responsabilidade | Onde |
|---|---|---|

## Fluxos

```mermaid
sequenceDiagram
  actor U as Usuário
  participant W as App
  U->>W: ...
```

## Dados

Onde cada dado vive, por quanto tempo, quem acessa. Ver `modelo-de-dados.md`.

## Ambientes

| Ambiente | URL | Dispara |
|---|---|---|
| Preview | `*.workers.dev` | PR |
| Staging | https://staging.<p>.myptr.cc | merge na main |
| Produção | https://<p>.myptr.cc | release |
| Docs | https://docs.<p>.myptr.cc | merge na main do repo docs |

## Fronteiras de confiança e segurança

Ver `seguranca.md`.

## Decisões

Lista dos ADRs com uma linha cada.
