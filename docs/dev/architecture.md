# Arquitetura

## Estrutura

```
zoren-workstation/
├── install.sh          # bootstrap + orquestrador (único ponto de entrada)
├── lib/
│   ├── logger.sh       # log em arquivo + mensagens coloridas
│   ├── helpers.sh      # run/run_sudo/write_*/shell_snippet… (base do dry-run)
│   ├── system.sh       # detecção de distro + abstração pkg_* (apt hoje)
│   ├── ui.sh           # Whiptail com fallback para texto
│   ├── registry.sh     # registro de módulos/perfis + resolução de dependências
│   └── installer.sh    # executa módulos isolando falhas + relatório
├── modules/            # um arquivo por programa (ou grupo pequeno de afins)
├── profiles/           # listas de módulos pré-marcados (*.conf)
├── configs/            # arquivos copiados/linkados para a home
├── tests/run.sh        # testes sem dependências externas
├── scripts/            # geração de docs
├── docs/               # este site (VitePress)
└── deploy/             # worker do Cloudflare para `curl https://domínio | bash`
```

## Fluxo de execução

```
curl … | bash
   │
   ▼
install.sh ── sem lib/ ao lado? ──► bootstrap: baixa tarball → ~/.zoren-workstation/src → exec
   │ (já no projeto)
   ▼
carrega lib/*  ·  carrega modules/* (registram metadados)  ·  carrega profiles/*
   │
   ▼
parse de argumentos ──► --help / --list / --list-profiles → sai
   │
   ▼
detect_system (Ubuntu · Kubuntu · Mint · Pop!_OS · Debian)
   │
   ├─ --profile / --modules ─────────────────────┐
   │                                              │
   └─ interativo:                                 │
        menu de perfil                            │
            ▼                                     │
        checklist (pré-marcado pelo perfil)       │
            ▼                                     ▼
        resolve_order: dependências entram sozinhas, em ordem topológica
            ▼
        resumo + "Deseja continuar?"
            ▼
        sudo -v (keep-alive) — pulado no dry-run
            ▼
   ┌──► para cada módulo, em ordem:
   │        dependência falhou?  ──► ⊘ bloqueado
   │        já instalado?        ──► ✓ já instalado
   │        ( set -e; install_<id> )   ← subshell: falha só derruba este módulo
   │        validate_<id>        ──► ✓ ok  /  ✗ falhou
   └────────┘ (SEMPRE segue para o próximo)
            ▼
        relatório final · passos manuais · caminho do log · exit 0/1
```

## Decisões de projeto

**Sem `set -e` global.** O requisito é "nenhuma falha interrompe o processo". O orquestrador
usa `set -uo pipefail`; cada `install_<id>` roda num subshell com `set -e`, então o
primeiro comando que falha aborta *aquele módulo* e só ele. Detalhe importante: o subshell é
chamado como comando simples (`( set -e; install_x ); rc=$?`) — dentro de `if`/`||` o bash
desliga o `set -e`.

**Todo efeito colateral passa por helpers.** É o que dá o `--dry-run` a todos os módulos
sem esforço, e centraliza log e tratamento de erro.

**Snippets de shell em vez de editar `.bashrc`/`.zshrc`.** Cada módulo grava
`~/.zoren-workstation/shell.d/<nome>.sh`; um único bloco no rc faz `source` de todos. O
Oh My Zsh pode reescrever o `.zshrc` sem perder nada — e no futuro dá para apontar essa
pasta para seus dotfiles.

**Estado em arquivos, não em variáveis.** Módulos rodam em subshells; marcadores
(`apt-updated`) e notas finais vão para um diretório temporário da execução (`$RUN_DIR`).

**Execução remota segura.** O `install.sh` define tudo dentro de funções e só chama `main`
na última linha — um download interrompido não executa meio script.

## Camada de sistema

`lib/system.sh` expõe `DISTRO_BASE` (ubuntu/debian), `DISTRO_CODENAME` (Mint/Pop!_OS usam o do Ubuntu),
`ARCH`, `DESKTOP`, `is_kde` e as funções `pkg_*`:

| Função | O que faz |
|---|---|
| `pkg_update [force]` | `apt-get update`, no máximo uma vez por execução |
| `pkg_install a b c` | instala só o que falta |
| `pkg_install_optional x` | instala se houver candidato; senão só avisa |
| `pkg_is_installed` / `pkgs_installed` | consulta |
| `pkg_install_deb arquivo` | `.deb` local resolvendo dependências |
| `pkg_add_repo nome chave linha` | repositório de terceiros com `signed-by` |

Para suportar Fedora/Arch: detectar a família em `detect_system` e implementar estas funções
para o novo `PKG_MANAGER`. Os módulos que só usam `pkg_*` passam a funcionar; os que têm
repositório próprio (Docker, 1Password) precisam de uma ramificação.

## Pontos de extensão previstos

Veja o [roadmap](/roadmap): `~/.zoren-workstation/config.env` (hoje), YAML/JSON, modo
`--yes` (já existe), atualização de módulos, dotfiles e GitHub Releases.
