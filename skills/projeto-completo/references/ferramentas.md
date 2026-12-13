# Skills e conectores: qual usar para quê

O usuário mantém vários conectores MCP e skills instalados. Antes de fazer algo à mão,
confira se há um que faça. Os nomes das ferramentas mudam (prefixos com UUID), então
procure pelo nome do serviço na lista de ferramentas da sessão; as adiadas carregam com
ToolSearch (`select:<nome>` ou busca por palavra: "figma", "supabase", "vercel").

## Mapa de necessidades

| Necessidade | Primeira escolha | Alternativas |
|---|---|---|
| Design de interface, design system, protótipo | **Figma** (`create_new_file`, `create_session`, `use_figma`, `search_design_system`, `get_figma_skill`, `generate_image`, `generate_vector_illustration`) | protótipo HTML só se o Figma não estiver disponível, e ainda assim seguindo `design.md` |
| Diagramas (arquitetura, fluxos) | Mermaid nos docs; **FigJam** (`generate_diagram`) para versões visuais | |
| Ilustrações, ícones, imagens do produto | Figma (`generate_vector_illustration`, `generate_image`) | |
| Banco relacional, auth, storage, funções | **Supabase** (`create_project`, `apply_migration`, `execute_sql`, `get_advisors`, `deploy_edge_function`, `create_branch` para staging) | Cloudflare D1/R2/KV, Neon |
| Deploy de app web com SSR/funções | **Vercel** (`create_project`, `create_deployment`, `get_runtime_logs`, domínios) | Netlify, Cloudflare Workers |
| Deploy de site estático | **GitHub Pages** quando bastar (preferência do usuário); Cloudflare Workers com assets quando precisar de cabeçalhos próprios, staging ou previews | Netlify, Vercel |
| API de borda leve | Cloudflare Workers | Supabase Edge Functions, Vercel Functions |
| DNS de `myptr.cc` | API do Cloudflare com o token do usuário (o conector Cloudflare atual não faz DNS) | |
| Docs de biblioteca, versões atuais | **Context7** | busca web |
| Documentos para outras pessoas, planilhas, slides | Google Docs/Sheets/Slides, Claude Docs, artifacts | |
| Código e segurança | GitHub (`gh`), Semgrep MCP, skills de code review | |
| Pesquisa | busca web, agente web-fetch, skill de deep research | |

## Como registrar

`docs/ferramentas.md` no projeto: uma tabela com necessidade → ferramenta → status
(conectado, precisa autorizar, indisponível) → conta/organização usada. Atualize quando o
usuário conectar algo novo.

## Cuidados

- Conector conectado não é permissão para criar coisas: tudo o que cria recurso externo
  (projeto Supabase, projeto Vercel, arquivo Figma compartilhado, DNS) entra no plano de
  execução e só roda depois da aprovação. Criar arquivos de design no Figma do usuário
  para mostrar direções visuais é parte do design e pode ser feito antes.
- Recursos com custo (Supabase acima do plano grátis, Vercel Pro, `confirm_cost`) exigem
  pergunta explícita com o valor.
- Segredos gerados por conectores (chaves Supabase, tokens Vercel) vão direto para GitHub
  Secrets ou variáveis da plataforma, nunca para arquivos ou chat.
