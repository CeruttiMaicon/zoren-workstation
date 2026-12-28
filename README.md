# Zoren Workstation

Provisiona uma workstation Linux logo após uma instalação limpa — **Ubuntu, Kubuntu, Linux Mint, Pop!_OS e Debian** — com perfis, módulos, dependências automáticas, `--dry-run`, log e relatório final. Bash puro.

```bash
curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash
# ou, sem curl:
wget -qO- https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash
# ou
bash <(curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh)
# só simular, sem alterar nada:
curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash -s -- --dry-run
```

📖 Documentação completa (VitePress): `npm run docs:dev` · publicada em **https://ceruttimaicon.js.org/zoren-workstation/**

## O que ele faz

- **Menu Whiptail**: escolha um perfil (Essencial, Gaming, Laravel, Projetos, Zoren Full ou Personalizado) → ajuste o checklist → confira o resumo → confirme.
- **Dependências automáticas**: marcou Composer? O PHP entra sozinho.
- **Falha isolada**: se o Cursor falhar, Docker e Node continuam. Módulos que dependem de um que falhou são marcados como bloqueados.
- **Já instalado? Pula.** Cada módulo detecta o que já existe.
- **Relatório final** com ✓/✗, tempo por módulo, passos manuais pendentes e o caminho do log (`~/.zoren-workstation/logs/install.log`).
- **`--dry-run`**: mostra cada comando, arquivo e repositório, sem executar nada.

```
======================================
Resumo da Instalação
======================================

✓ Docker                 1m 12s
✓ PHP                    18s
✓ Composer               4s
✗ Cursor                 validação falhou

Log completo:
  ~/.zoren-workstation/logs/install.log
```

## Uso

```bash
./install.sh                              # menu interativo
./install.sh --dry-run --profile laravel  # simula um perfil
./install.sh -y -m docker,node,zsh        # automático, módulos específicos
./install.sh --profile laravel --exclude bun
./install.sh --list                       # módulos
./install.sh --list-profiles              # perfis
./install.sh --help
```

Opções completas e variáveis de ambiente: [`docs/guide/cli.md`](docs/guide/cli.md).

## Perfis

| Perfil | Módulos |
|---|---|
| `laravel` | docker, php, composer, node, bun, git, zsh, starship, cursor, chrome |
| `essencial` | 1password, chrome, spotify (com logins), docker, git, nvm, node, zsh, starship, zshmap |
| `projetos` | 1password, docker, git, nvm, node, pnpm, zsh, zshmap, projects, projects-start |
| `gaming` | steam, chrome, discord, openrgb |
| `zoren-full` | a lista de pós-formatação: 1Password + agente SSH, git signing, ZSH + ZshMap, apps, fontes, Docker, VS Code Sync, OpenDeck, OpenLogi, Obsidian o dock e os atalhos do GNOME, apps ao iniciar o perfil do OpenLogi, logins guiados e Ollama |

## Estrutura

```
install.sh        bootstrap + orquestrador
lib/              logger · helpers (base do dry-run) · system (distro/pkg_*) · ui · registry · installer
modules/          um arquivo por programa: docker.sh, php.sh, node.sh, bun.sh, git.sh, zsh.sh, starship.sh,
                  chrome.sh, cursor.sh, vscode.sh, steam.sh, fonts.sh, kde.sh, onepassword.sh, zshmap.sh, apps.sh, base.sh
profiles/         listas de módulos pré-marcados (*.conf)
configs/          arquivos copiados para a home (zshmap.yml, starship.toml)
tests/run.sh      orquestrador dos testes (veja "Testes")
docs/             site VitePress
logs/             logs locais de desenvolvimento
```

## Fluxograma

```mermaid
flowchart TD
    A["curl … | bash"] --> B{"lib/ ao lado?"}
    B -- não --> C["bootstrap: baixa o projeto<br/>~/.zoren-workstation/src"] --> D
    B -- sim --> D["carrega lib/ · modules/ · profiles/"]
    D --> E["detecta distro<br/>(Ubuntu/Kubuntu/Mint/Pop!_OS/Debian)"]
    E --> F{"--profile / --modules?"}
    F -- sim --> H
    F -- não --> G["menu de perfil → checklist (Whiptail)"] --> H["resolve dependências<br/>(ordem topológica)"]
    H --> I["resumo + 'Deseja continuar?'"]
    I --> J{"para cada módulo"}
    J --> K{"dependência falhou?"}
    K -- sim --> L["⊘ bloqueado"]
    K -- não --> M{"já instalado?"}
    M -- sim --> N["✓ já instalado"]
    M -- não --> O["install_&lt;id&gt; (subshell com set -e)"]
    O --> P["validate_&lt;id&gt;"]
    P -- ok --> Q["✓"]
    P -- erro --> R["✗"]
    L & N & Q & R --> J
    J -- fim --> S["relatório final + log + passos manuais"]
```

## Criar um módulo

Um arquivo em `modules/`, sem registrar em lugar nenhum:

```bash
module_register lazygit label="lazygit" category="Dev" deps="base" cmd="lazygit" desc="TUI para git"

install_lazygit()  { pkg_install lazygit; }
validate_lazygit() { lazygit --version >/dev/null; }
```

Use sempre os helpers (`pkg_install`, `run`, `run_sudo`, `write_*_file`, `shell_snippet`…) para que o `--dry-run` cubra o módulo. Guia completo: [`docs/dev/add-module.md`](docs/dev/add-module.md).

## Desenvolvimento

```bash
npm install
npm test            # tests/run.sh
npm run docs:dev    # site local
npm run docs:build  # build (copia install.sh para docs/public e gera o catálogo)
```

`shellcheck -x install.sh lib/*.sh modules/*.sh` é rodado no CI.

## Publicação

- **GitHub Pages**: [`docs/deploy/github-pages.md`](docs/deploy/github-pages.md) — o workflow `.github/workflows/pages.yml` publica site + `install.sh`.
- **Endereço**: project site do GitHub Pages sob o domínio do [site pessoal](https://ceruttimaicon.js.org/), em `/zoren-workstation/`. Não exige DNS próprio.

## Roadmap

Config YAML/JSON, autoinstall do Ubuntu, atualização de módulos, instalação remota, dotfiles, GitHub Releases com checksum, outras distros — veja [`docs/roadmap.md`](docs/roadmap.md).

## Licença

MIT

## Testes

```bash
tests/run.sh shellcheck   # ou: shfmt, quality, unit, dry-run, integration, compatibility, all
npm test                  # só os testes unitários
```

As ferramentas (ShellCheck, shfmt e Bats) são baixadas na primeira execução, em versões fixas, sem `sudo`.
O `integration` pede Docker e instala de verdade: ferramentas de shell, PHP, Composer, Node e Docker, com reinstalação, falhas e recuperação.
Cada arquivo de `tests/integration/` roda em um container novo (`tests/docker/run-tests.sh docker` roda só um).
O teste do Docker usa um container **privilegiado**, porque precisa de `systemd`: ele tem acesso amplo ao computador enquanto roda.
O `compatibility` repete a instalação real no Ubuntu LTS, no Ubuntu mais novo e no Debian estável. O workflow **Compatibilidade**
faz o mesmo em máquinas virtuais, e no Kubuntu, Zorin OS e Pop!_OS sobre o sistema das ISOs oficiais. Resultados em [compatibilidade](docs/compatibilidade.md); detalhes em [testes](docs/dev/testes.md).

**Antes de cada push** o hook roda ShellCheck, shfmt, testes unitários e o dry-run dos perfis, sem instalar nada.
O `npm install` liga o hook; sem ele, `scripts/setup-hooks.sh` (e `--remove` para desligar).

**No GitHub os testes só rodam quando pedidos:** comente `/test` em uma PR, ou use *Actions → Testes → Run workflow*.
Eles repetem essas verificações e instalam de verdade em containers; o resultado aparece na PR como o status `/test`.
O push na `main` publica o site e o instalador **sem** esperar testes: a garantia é o `pre-push`, que não faz instalações reais.
