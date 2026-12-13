---
name: exemplo
description: Skill de exemplo do repositório yamsol-skills. Use quando o usuário pedir para testar se as skills do repositório estão instaladas, ou disser "teste a skill de exemplo".
---

# Skill de exemplo

Esta skill existe só para confirmar que a instalação funcionou.

Quando for acionada:

1. Responda em português: "A skill de exemplo do yamsol-skills está funcionando."
2. Diga de onde ela foi carregada (Claude Code via plugin, ou claude.ai via upload), se você souber.

## Como usar este arquivo como modelo

- Copie a pasta `skills/exemplo` para `skills/<nome-da-skill>`.
- Troque `name` e `description` no cabeçalho. A `description` é o que faz o Claude decidir usar a skill: diga o que ela faz **e quando usar**.
- Escreva as instruções aqui embaixo. Arquivos de apoio (modelos, scripts, referências) podem ficar na mesma pasta e ser citados pelo caminho relativo.
