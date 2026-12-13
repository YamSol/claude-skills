# Checklist antes de dizer que está pronto

Marque só o que foi conferido de fato (URL aberta, comando rodado). O que não foi, diga.

## Produto

- [ ] Todos os RF "Must" do marco atendidos, cada um com teste ou verificação manual registrada.
- [ ] Fluxos principais rodados no navegador em produção (não só em staging).
- [ ] Estados de erro e vazio testados com entradas inválidas reais.
- [ ] Acessibilidade: axe sem violações sérias; navegação por teclado nas telas principais.
- [ ] Responsivo em largura de celular.

## Infra

- [ ] `https://<p>.myptr.cc`, `https://staging.<p>.myptr.cc`, `https://docs.<p>.myptr.cc`
      (e API, se houver) respondem com certificado válido.
- [ ] Staging com `noindex`; produção sem.
- [ ] Cabeçalhos de segurança presentes (CSP, HSTS, nosniff, Referrer-Policy).
- [ ] Nenhum registro DNS órfão ou de teste sobrando (filtre pelo `comment` do projeto).

## GitHub

- [ ] Ruleset ativo na `main` com `ci` e `security` obrigatórios.
- [ ] Ambientes `staging` e `production` com as regras certas.
- [ ] Secret scanning, push protection, Dependabot, reporte privado ligados.
- [ ] Último run de CI, Security, Deploy e Docs verde.
- [ ] Kanban coerente: nada "Em andamento" esquecido; issues do marco fechadas.
- [ ] Release publicada com changelog.
- [ ] README do repositório principal: o que é, link para app e docs, como rodar local,
      como contribuir. Perfil da org preenchido.
- [ ] Nenhum `Co-Authored-By` ou atribuição a IA em commits, PRs ou arquivos
      (`git log --format=%B | Select-String -Pattern 'Co-Authored-By|Generated with'`).

## Entrega ao usuário

- URLs, o que foi verificado e como, o que não foi, custos, pendências e próximos passos.
- `docs/ESTADO.md` atualizado.
