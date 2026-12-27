---
layout: home

hero:
  name: Zoren Workstation
  text: Formatou o PC? Um comando e pronto.
  tagline: Provisiona uma workstation Ubuntu/Kubuntu/Debian com perfis, módulos, dry-run e relatório final. Bash puro, sem surpresas.
  actions:
    - theme: brand
      text: Começar
      link: /guide/getting-started
    - theme: alt
      text: Ver módulos
      link: /modules/
    - theme: alt
      text: Criar um módulo
      link: /dev/add-module

features:
  - icon: 🧩
    title: Modular
    details: Cada programa é um módulo com install() e validate(). Dependências resolvidas sozinhas (Composer puxa o PHP).
  - icon: 🛡️
    title: Falha isolada
    details: Se o Cursor falhar, Docker e Node continuam. No fim você recebe um relatório com ✓ e ✗ e o caminho do log.
  - icon: 🔍
    title: Dry-run
    details: "--dry-run mostra exatamente o que seria instalado, sem alterar nada na máquina."
  - icon: 🖥️
    title: Interface amigável
    details: Menu Whiptail com perfis (Essencial, Gaming, Laravel, Projetos, Zoren Full) ou seleção personalizada.
---

## Instalação

```bash
curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash
```

Quer só ver o que aconteceria?

```bash
curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash -s -- --dry-run
```
