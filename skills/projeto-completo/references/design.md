# Design: identidade própria, no Figma

## O que o usuário não aceita

Interface com cara de template, a "padrão Claude":

- cartões brancos ou cinza com borda fina e cantos arredondados para tudo;
- um acento qualquer (teal, roxo, azul) em botões, sem relação com o produto;
- hero centralizado: título grande, subtítulo cinza, botão, "drop zone" tracejada;
- fonte do sistema ou Inter em tudo, sem hierarquia tipográfica pensada;
- ícones genéricos, gradientes suaves, sombras leves, emoji como ilustração;
- layout de dashboard de template: barra lateral + tabela + cartões de métrica.

Se o resultado puder ser trocado pelo de outro produto qualquer sem ninguém notar, está
errado.

## Processo

1. **Brief visual** (em `interface.md`): público, contexto de uso (celular? competição?
   à noite?), tom (técnico, lúdico, esportivo, editorial), referências do universo do
   produto (para um app de cubo: a geometria do cubo, cores de face, notação de
   movimentos, cronômetros de competição, planilhas de resultados da WCA) e o que evitar.
2. **Direções visuais:** 2 ou 3 direções realmente diferentes no Figma (não variações de
   cor). Cada uma com: conceito em uma frase, paleta, par tipográfico, um elemento gráfico
   próprio (padrão, grid, ilustração, forma), e a tela principal aplicada. Mostre ao
   usuário e espere a escolha. Pode misturar elementos se ele pedir.
3. **Design system** no arquivo escolhido: variáveis (cores com modos claro/escuro,
   espaçamentos, raios), estilos de texto, componentes com variantes e estados (padrão,
   hover, foco, desativado, erro, carregando).
4. **Telas** em desktop e celular, com todos os estados de `interface.md` (vazio,
   carregando, erro, sucesso, dados grandes), microinterações descritas (o que se move,
   quando, por quê).
5. **Protótipo** clicável no Figma ligando as telas do fluxo principal.
6. **Handoff:** links do Figma em `interface.md`; tokens exportados para o código
   (variáveis CSS geradas das variáveis do Figma); componentes no código com os mesmos
   nomes. Revisar a implementação contra o Figma (screenshots) antes de mesclar.

## Uso do conector Figma

- Comece com `whoami`; se houver `get_figma_skill`, leia as orientações que ele dá.
- `create_new_file` para o arquivo do projeto, `create_session` com a chave do arquivo e a
  descrição da tarefa, e reuse o `sessionId` nas chamadas seguintes.
- `use_figma` para criar frames, variáveis, componentes e telas;
  `generate_vector_illustration` e `generate_image` para elementos gráficos próprios;
  `get_screenshot` para conferir o que foi feito e mostrar ao usuário.
- Se o usuário tiver bibliotecas (`get_libraries`, `search_design_system`), considere-as,
  sem deixar que imponham a cara genérica.
- Se o Figma não estiver disponível, diga ao usuário e siga o mesmo processo em HTML,
  com a mesma exigência de identidade.

## Acessibilidade continua obrigatória

Identidade não justifica contraste baixo, foco invisível ou informação só por cor.
WCAG 2.2 AA em todas as direções.

## Limites do Figma no plano Starter

- Até 3 páginas por arquivo: use "Directions", "Design system" e "Screens".
- O MCP tem um limite de chamadas no Starter, e ele acaba no meio do trabalho. Gaste pouco:
  monte cada tela inteira numa chamada só, faça poucas capturas e não use chamadas só de
  leitura que dá para evitar. Antes de começar, avise o usuário do limite e registre os
  tokens nos docs a cada etapa, para nada se perder se o limite chegar.