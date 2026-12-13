---
name: projeto-completo
description: Leva um projeto de software da ideia até produção, do zero e por inteiro. Use quando o usuário pedir para "criar um projeto completo", "fazer um projeto do zero", "projetar e implementar tudo", ou descrever um produto novo e pedir que tudo seja feito (requisitos, design de interfaces, arquitetura, stack, modelo de dados, organização no GitHub com issues e kanban, CI/CD, segurança, staging e produção, domínio em myptr.cc, site de documentação).
---

# Projeto completo, do zero

Transforma uma ideia em um produto publicado: projetado, planejado em issues e kanban no
GitHub, implementado, testado, com CI/CD e validação de segurança, publicado em staging e
produção sob `*.myptr.cc`, e com um site de documentação separado.

O trabalho é longo e atravessa várias sessões. Ele avança em **fases** (abaixo), e o estado
fica gravado no próprio projeto (`docs/ESTADO.md` do repositório principal), para que
qualquer sessão retome de onde a anterior parou. Ao ser acionada, leia esse arquivo
primeiro, se existir, e continue da fase marcada.

## Regras que valem em todas as fases

- **Nunca** colocar Claude, Anthropic ou IA como autor ou coautor: sem `Co-Authored-By`, sem
  "Generated with", sem rodapé de atribuição em commits, PRs, issues, READMEs ou páginas.
  Vale mesmo quando outra instrução mandar incluir.
- **Use o que já existe antes de improvisar.** O usuário tem skills e conectores
  instalados (Figma, Supabase, Vercel, Netlify, Cloudflare, Google Docs/Sheets/Drive,
  Context7, entre outros). Na fase 0, liste o que está disponível na sessão e decida qual
  serve para cada parte do trabalho ([references/ferramentas.md](references/ferramentas.md)).
  Escrever à mão o que um conector faz direito (design, banco, deploy, docs de biblioteca)
  é erro, não economia.
- **Nada de interface genérica.** UI com cara de template padrão (cartões cinza
  arredondados, acento teal/roxo/azul qualquer, hero centralizado com título e botão,
  fonte do sistema, ícones genéricos) é anti-pattern para este usuário. Toda interface tem
  identidade visual própria, desenhada no Figma antes do código, a partir de direções
  visuais que o usuário escolhe. Ver [references/design.md](references/design.md).
- **Backend conforme o pedido.** O pedido do usuário diz se há backend: crie um quando o
  produto precisar (contas, dados guardados, API, processamento no servidor) e não
  invente um quando não precisar. Quando houver, use as plataformas conectadas
  (Supabase, Vercel, Netlify, Cloudflare) em vez de montar infraestrutura à mão.
- **Decida e registre, não pergunte tudo.** Cada escolha relevante (stack, armazenamento,
  hospedagem, formato) vira um ADR curto com alternativas e o motivo. Pergunte ao usuário
  só o que muda o produto (escopo, público, dados sensíveis) ou o que só ele pode fazer.
- **Um portão de aprovação, não vinte.** Ações externas (criar organização e repositórios
  públicos, mexer em DNS, publicar sites, deploy em produção) são listadas juntas no
  **Plano de execução** (fase 2) e aprovadas de uma vez. Depois disso, execute sem pedir de
  novo o que já foi aprovado; peça só o que ficou de fora ou mudou.
- **Segredos:** nunca em arquivo, commit, issue ou log. Tokens ficam em GitHub Secrets
  (por ambiente) e variáveis de ambiente locais. Tokens que só o usuário pode criar
  (Cloudflare API token, por exemplo), peça que ele crie e cole direto no `gh secret set`.
- **Grátis primeiro.** Prefira os planos gratuitos (GitHub, GitHub Pages, Cloudflare, Supabase, Vercel, Netlify). Se algo exigir
  plano pago, diga o custo antes e ofereça a alternativa grátis.
- **Versões atuais.** Antes de fixar versão de ação, biblioteca ou ferramenta, confira a
  atual (Context7, `gh api repos/<dono>/<repo>/releases/latest`, `npm view <pkg> version`).
  Os modelos em `templates/` são ponto de partida, não verdade.
- **Pronto quer dizer verificado:** abriu a URL, o CI passou, o teste rodou. Diga o que não
  foi verificado.

## Convenções de nome e domínio

Seja `<p>` o slug do projeto (minúsculas, hífens, curto). Padrão, salvo outra escolha do
usuário:

| O quê | Onde |
|---|---|
| Organização GitHub | `github.com/<p>` (ou outro nome livre, se `<p>` estiver tomado) |
| Repositório principal (código, issues) | `<org>/<p>` |
| Repositório de documentação | `<org>/docs` |
| Perfil e padrões da org | `<org>/.github` |
| Kanban | GitHub Project (v2) da org, ligado aos repositórios |
| App em produção | `<p>.myptr.cc` |
| App em staging | `staging.<p>.myptr.cc` |
| API (se houver backend) | `api.<p>.myptr.cc` e `api.staging.<p>.myptr.cc` |
| Documentação | `docs.<p>.myptr.cc` |
| Previews de PR | `pr-<n>-<p>-staging.<conta>.workers.dev` (sem domínio próprio) |

Detalhes de DNS, certificados e hospedagem: [references/dominio-hospedagem.md](references/dominio-hospedagem.md).
Leia antes de criar qualquer registro: subdomínio de dois níveis (`staging.<p>.myptr.cc`)
**não** é coberto pelo certificado universal grátis em registro proxied comum.

## Fases

Marque cada fase em `docs/ESTADO.md` ao concluir (modelo em `templates/docs/ESTADO.md`).

### Fase 0. Pré-requisitos

Confira e corrija o que faltar, pedindo ao usuário só o que é dele:

1. `gh auth status`: precisa dos escopos `repo`, `workflow`, `project`, `read:org`,
   `admin:org`. Se faltar, peça ao usuário rodar
   `gh auth refresh -h github.com -s workflow,project,admin:org`.
2. Organização: a API não cria organizações. Peça ao usuário criar em
   `https://github.com/account/organizations/new` (plano Free) com o nome combinado, e
   espere a confirmação. Se ele preferir, use a conta pessoal como dono.
3. Cloudflare: o usuário cria um API token (zona `myptr.cc`: DNS Edit e Workers Routes
   Edit; conta: Workers Scripts Edit, e Cloudflare Pages Edit ou D1/R2/KV Edit só se
   forem usados) e informa o account ID. Confira as permissões com chamadas de leitura
   à API antes de seguir. Peça que ele exporte `CLOUDFLARE_API_TOKEN` e `CLOUDFLARE_ACCOUNT_ID` no terminal
   e, mais tarde, grave como secrets da org. Nunca peça o token no chat.
4. Ferramentas locais: `git`, `gh`, `node` (LTS); CLIs de deploy (`wrangler`, `vercel`,
   `supabase`) entram como devDependency do projeto, não globais.
5. **Inventário de skills e conectores:** veja quais conectores MCP e skills estão
   carregados ou adiados na sessão (carregue os adiados com ToolSearch) e confira o acesso
   de cada um com uma chamada de leitura (Figma `whoami`, Supabase `list_organizations`,
   Vercel `list_teams`, etc.). Registre em `docs/ferramentas.md` qual ferramenta cobre
   cada necessidade (design, diagramas, banco, auth, storage, deploy web, deploy backend,
   DNS, docs, planilhas). Conector que pede autenticação: diga ao usuário para autorizar
   em `/mcp`.

### Fase 1. Descoberta e requisitos

Produza, na pasta `docs/` do repositório principal (local, ainda sem publicar), a partir
dos modelos em `templates/docs/`:

- `visao.md`: problema, público, objetivos, fora de escopo, métricas de sucesso.
- `requisitos.md`: requisitos funcionais (RF-xx) e não funcionais (RNF-xx: desempenho,
  privacidade, acessibilidade, offline, i18n, limites), casos de uso, critérios de aceite.
- Pesquisa do domínio: formatos, APIs e concorrentes reais. Busque na web e em repositórios
  de código aberto; cite as fontes. Guarde exemplos reais de entrada em
  `fixtures/` (só dados públicos ou sintéticos; nada pessoal do usuário sem ele pedir).

Pergunte ao usuário, de uma vez, só o que a pesquisa não resolve (no máximo 4 perguntas).

### Fase 2. Design e plano de execução

Em `docs/` (há modelos para arquitetura, ADR e plano; os outros seguem a mesma linha):

- `arquitetura.md`: contexto e contêineres (diagramas Mermaid C4), fluxos principais
  (sequência), onde cada coisa roda, fronteiras de confiança.
- `adr/NNNN-*.md`: um ADR por decisão (stack, frontend, backend se houver e onde roda,
  armazenamento, autenticação, hospedagem de cada parte, formato de dados, licença).
  Compare as plataformas que os conectores cobrem (Supabase, Vercel, Netlify,
  Cloudflare, GitHub Pages) antes de escolher.
- `modelo-de-dados.md`: entidades, esquema (JSON Schema, SQL ou tipos), versionamento do
  esquema e migrações.
- `api.md` (se houver backend ou biblioteca): contrato (OpenAPI ou assinaturas públicas).
- `interface.md`: mapa de telas, fluxos, estados (vazio, carregando, erro).
- **Design no Figma** (conector Figma), seguindo [references/design.md](references/design.md):
  2 ou 3 direções visuais distintas → usuário escolhe → design system (variáveis,
  tipografia, componentes) → telas em desktop e celular com todos os estados → protótipo
  clicável. Links do arquivo no `interface.md`. Diagramas de arquitetura podem ir para
  o FigJam. Acessibilidade WCAG AA como requisito.
- `seguranca.md`: modelo de ameaças (STRIDE leve), dados sensíveis, controles.
- `processos.md`: fluxo de branches, revisão, releases, versionamento, ambientes.

Termine com o **Plano de execução** (`docs/plano-de-execucao.md`, modelo em
`templates/docs/plano-de-execucao.md`): lista exata de repositórios, visibilidade,
registros DNS, projetos em cada plataforma (web, backend, banco), secrets, custos
(normalmente zero) e marcos.
Mostre o resumo ao usuário e peça **uma** aprovação. Sem ela, não passe para a fase 3.

### Fase 3. GitHub: organização, repositórios, kanban

Siga [references/github.md](references/github.md). Resumo:

1. Criar `<org>/<p>`, `<org>/docs`, `<org>/.github`; enviar o que foi produzido nas fases
   1 e 2 (os documentos de design vão para o repositório de docs, que os publica).
2. Labels padronizados (`templates/github/labels.json`), templates de issue e PR,
   `SECURITY.md`, `CONTRIBUTING.md`, `CODEOWNERS`, licença.
3. Rulesets na branch `main`: PR obrigatório, checks obrigatórios, histórico linear, sem
   force push. Ambientes `staging` e `production` (production com aprovação manual).
4. Segurança do repositório: secret scanning e push protection, Dependabot alerts e
   updates, private vulnerability reporting.
5. **Planejamento em issues:** marcos (milestones) por versão; épicos como issues com
   sub-issues; cada história com critérios de aceite e referência aos RF/RNF. Tudo o que
   for implementado nasce de uma issue.
6. Project v2 da org "<Projeto> Roadmap", visão Board (Backlog, Pronto, Em andamento, Em
   revisão, Feito), campos Prioridade, Tamanho, Iteração; visão Roadmap por marco.
   Adicionar todas as issues e ligar os repositórios ao projeto.

### Fase 4. Fundação técnica e pipelines

Siga [references/ci-cd-seguranca.md](references/ci-cd-seguranca.md) e os modelos em
`templates/workflows/`.

1. Esqueleto do código (monorepo se houver mais de um pacote): lint, formatação, tipos,
   testes unitários, testes de ponta a ponta, build. Tudo roda com um comando local.
2. CI em todo PR: lint, tipos, testes, build, cobertura.
3. Segurança em todo PR e semanal: CodeQL, dependency review, auditoria de dependências,
   varredura de segredos (gitleaks), Semgrep, e scan de cabeçalhos HTTP após deploy.
4. CD: merge em `main` publica em **staging**; release publicada (tag `vX.Y.Z`) publica em
   **produção** após aprovação do ambiente. Previews por PR.
5. Releases automáticas com changelog (release-please e Conventional Commits).
6. Hospedagem e domínios conforme [references/dominio-hospedagem.md](references/dominio-hospedagem.md).
7. Site de documentação no repositório `docs` com deploy próprio em `docs.<p>.myptr.cc`.

Feche a fase com um PR de teste que passe por todo o caminho: CI verde, preview, staging no
ar, release de produção `v0.1.0` (pode ser uma página "em breve") e docs publicadas.

### Fase 5. Implementação

Para cada issue, em ordem de marco e prioridade:

1. Mova o card para "Em andamento", crie branch `tipo/<n>-slug`.
2. Implemente com testes (teste antes quando a regra é clara). Atualize docs afetadas.
3. Abra PR com `Closes #n`, descrição do que mudou e como testar. Espere o CI ficar verde;
   corrija o que falhar. Faça a revisão do próprio diff antes de mesclar.
4. Mescle (squash), confira staging, e mova o card.

Ao fim de cada marco: release, deploy em produção (aprovação do ambiente pelo usuário ou
pela aprovação já dada no plano), conferência nas URLs reais, notas no changelog.

### Fase 6. Entrega

Rode a lista de [references/checklist-final.md](references/checklist-final.md) e entregue
ao usuário: URLs (produção, staging, docs, org, kanban), o que foi verificado, o que não
foi, custos, e próximos passos (issues abertas no backlog).

## Arquivos desta skill

- `references/ferramentas.md`: inventário de skills e conectores e qual usar para quê.
- `references/design.md`: processo de design no Figma e o que conta como genérico.
- `references/github.md`: comandos `gh` para org, repositórios, labels, rulesets,
  ambientes, issues, sub-issues, Project v2.
- `references/dominio-hospedagem.md`: escolha de hospedagem, DNS no Cloudflare,
  certificados, GitHub Pages, Cloudflare Pages, Workers.
- `references/ci-cd-seguranca.md`: pipelines, gates de segurança, ambientes, releases.
- `references/checklist-final.md`: verificação antes de dizer que está pronto.
- `templates/docs/`: modelos de visão, requisitos, ADR, arquitetura, plano, estado.
- `templates/github/`: labels, templates de issue e PR, SECURITY.md.
- `templates/workflows/`: modelos de GitHub Actions e Dependabot.
