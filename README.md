# yamsol-skills

Minhas skills para o Claude, num só lugar. Este repositório segue o formato de
**plugin marketplace** do Claude Code, então funciona em três caminhos:

| Onde | Como instalar | Atualiza sozinho? |
|---|---|---|
| Claude Code (terminal e app desktop) | `/plugin marketplace add YamSol/claude-skills` e depois `/plugin install yamsol-skills@yamsol-skills` | Sim, com `/plugin marketplace update` |
| Outros agentes (Cursor, Codex etc.) | `npx skills add YamSol/claude-skills` | Rodando o comando de novo |
| claude.ai (plano individual) | Subir o `.zip` gerado por `scripts/build-zips.ps1` em Settings → Capabilities → Skills | Não: reenviar o zip a cada mudança |

> Skills enviadas ao claude.ai também aparecem sozinhas no Claude Code logado na
> mesma conta. Se você instalar pelos dois caminhos, a mesma skill aparece duas
> vezes; escolha um por máquina.

## Estrutura

```
.claude-plugin/
  marketplace.json   # lista o plugin deste repo (source "./")
  plugin.json        # nome e versão do plugin
skills/
  <nome-da-skill>/
    SKILL.md         # cabeçalho com name + description, depois as instruções
    ...              # arquivos de apoio opcionais
scripts/
  build-zips.ps1     # gera dist/<skill>.zip para o claude.ai
```

## Criar uma skill nova

1. Copie `skills/exemplo` para `skills/<nome>` (letras minúsculas e hífens).
2. Edite `name` e `description` no `SKILL.md` e escreva as instruções.
3. Suba a versão em `.claude-plugin/plugin.json` (`version`).
4. `git commit` e `git push`.
5. Para o claude.ai: `pwsh ./scripts/build-zips.ps1 <nome>` e envie `dist/<nome>.zip`.

## Validar antes de publicar

```
claude plugin validate .
```
