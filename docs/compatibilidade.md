# Compatibilidade

Gerado por `scripts/gen-compat-doc.sh` a partir das execuções reais dos testes. O que não aparece aqui não foi executado.

- **container**: módulos de terminal em um container descartável (`tests/matrix.sh`).
- **vm**: máquina virtual com systemd, a partir da imagem oficial da distribuição (`tests/vm/run-vm.sh`).
- **iso**: o sistema de arquivos da ISO oficial de desktop, em um container com systemd (`tests/iso/run-iso.sh`). Não passa pelo assistente de instalação da distro.
- Logins, dock e atalhos precisam de tela e **não são testados**.

## Resumo

| Distribuição | Versão | Nível | Passaram | Falharam | Data | Projeto |
|---|---|---|---|---|---|---|
| Debian | 13 | container | 12 | 0 | 2026-12-27 | 1.0.0 |
| Debian | 13 | vm | 38 | 0 | 2026-12-27 | 1.0.0 |
| Kubuntu | 26.04 | iso | 39 | 0 | 2026-12-27 | 1.0.0 |
| Kubuntu | 26.10 | iso | 39 | 0 | 2026-12-28 | 1.0.0 |
| Pop!_OS | 26.04 | iso | 38 | 0 | 2026-12-27 | 1.0.0 |
| Ubuntu | 26.04 | container | 12 | 0 | 2026-12-27 | 1.0.0 |
| Ubuntu | 26.04 | vm | 38 | 0 | 2026-12-27 | 1.0.0 |
| Ubuntu | 26.10 | container | 12 | 0 | 2026-12-27 | 1.0.0 |
| Ubuntu | 26.10 | vm | 38 | 0 | 2026-12-27 | 1.0.0 |
| Zorin OS | 18 | iso | 38 | 0 | 2026-12-27 | 1.0.0 |

## Detalhes

| Distribuição | Versão | Arquitetura | Nível | Módulo | Resultado | Erro |
|---|---|---|---|---|---|---|
| Debian | 13 | amd64 | container | bun | ✅ passou |  |
| Debian | 13 | amd64 | container | composer | ✅ passou |  |
| Debian | 13 | amd64 | container | docker | ✅ passou |  |
| Debian | 13 | amd64 | container | eza | ✅ passou |  |
| Debian | 13 | amd64 | container | git | ✅ passou |  |
| Debian | 13 | amd64 | container | node | ✅ passou |  |
| Debian | 13 | amd64 | container | nvm | ✅ passou |  |
| Debian | 13 | amd64 | container | php | ✅ passou |  |
| Debian | 13 | amd64 | container | pnpm | ✅ passou |  |
| Debian | 13 | amd64 | container | recuperação de falhas | ✅ passou |  |
| Debian | 13 | amd64 | container | starship | ✅ passou |  |
| Debian | 13 | amd64 | container | zsh | ✅ passou |  |
| Debian | 13 | amd64 | vm | 1password | ✅ passou |  |
| Debian | 13 | amd64 | vm | btop | ✅ passou |  |
| Debian | 13 | amd64 | vm | bun | ✅ passou |  |
| Debian | 13 | amd64 | vm | chrome | ✅ passou |  |
| Debian | 13 | amd64 | vm | claude | ✅ passou |  |
| Debian | 13 | amd64 | vm | composer | ✅ passou |  |
| Debian | 13 | amd64 | vm | cursor | ✅ passou |  |
| Debian | 13 | amd64 | vm | discord | ✅ passou |  |
| Debian | 13 | amd64 | vm | docker | ✅ passou |  |
| Debian | 13 | amd64 | vm | eza | ✅ passou |  |
| Debian | 13 | amd64 | vm | firacode | ✅ passou |  |
| Debian | 13 | amd64 | vm | flameshot | ✅ passou |  |
| Debian | 13 | amd64 | vm | fonts | ✅ passou |  |
| Debian | 13 | amd64 | vm | git | ✅ passou |  |
| Debian | 13 | amd64 | vm | inkscape | ✅ passou |  |
| Debian | 13 | amd64 | vm | insomnia | ✅ passou |  |
| Debian | 13 | amd64 | vm | kiro | ✅ passou |  |
| Debian | 13 | amd64 | vm | node | ✅ passou |  |
| Debian | 13 | amd64 | vm | nvm | ✅ passou |  |
| Debian | 13 | amd64 | vm | obs | ✅ passou |  |
| Debian | 13 | amd64 | vm | obsidian | ✅ passou |  |
| Debian | 13 | amd64 | vm | ollama | ✅ passou |  |
| Debian | 13 | amd64 | vm | opendeck | ✅ passou |  |
| Debian | 13 | amd64 | vm | openlogi | ✅ passou |  |
| Debian | 13 | amd64 | vm | openrgb | ✅ passou |  |
| Debian | 13 | amd64 | vm | orca | ✅ passou |  |
| Debian | 13 | amd64 | vm | php | ✅ passou |  |
| Debian | 13 | amd64 | vm | pnpm | ✅ passou |  |
| Debian | 13 | amd64 | vm | segunda execução | ✅ passou |  |
| Debian | 13 | amd64 | vm | spotify | ✅ passou |  |
| Debian | 13 | amd64 | vm | starship | ✅ passou |  |
| Debian | 13 | amd64 | vm | steam | ✅ passou |  |
| Debian | 13 | amd64 | vm | tailscale | ✅ passou |  |
| Debian | 13 | amd64 | vm | update | ✅ passou |  |
| Debian | 13 | amd64 | vm | vlc | ✅ passou |  |
| Debian | 13 | amd64 | vm | vscode | ✅ passou |  |
| Debian | 13 | amd64 | vm | warp | ✅ passou |  |
| Debian | 13 | amd64 | vm | zsh | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | 1password | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | btop | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | bun | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | chrome | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | claude | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | composer | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | cursor | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | discord | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | docker | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | eza | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | firacode | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | flameshot | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | fonts | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | git | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | inkscape | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | insomnia | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | kde | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | kiro | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | node | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | nvm | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | obs | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | obsidian | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | ollama | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | opendeck | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | openlogi | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | openrgb | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | orca | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | php | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | pnpm | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | segunda execução | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | spotify | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | starship | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | steam | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | tailscale | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | update | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | vlc | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | vscode | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | warp | ✅ passou |  |
| Kubuntu | 26.04 | amd64 | iso | zsh | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | 1password | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | btop | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | bun | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | chrome | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | claude | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | composer | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | cursor | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | discord | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | docker | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | eza | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | firacode | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | flameshot | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | fonts | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | git | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | inkscape | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | insomnia | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | kde | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | kiro | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | node | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | nvm | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | obs | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | obsidian | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | ollama | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | opendeck | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | openlogi | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | openrgb | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | orca | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | php | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | pnpm | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | segunda execução | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | spotify | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | starship | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | steam | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | tailscale | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | update | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | vlc | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | vscode | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | warp | ✅ passou |  |
| Kubuntu | 26.10 | amd64 | iso | zsh | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | 1password | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | btop | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | bun | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | chrome | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | claude | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | composer | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | cursor | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | discord | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | docker | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | eza | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | firacode | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | flameshot | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | fonts | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | git | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | inkscape | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | insomnia | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | kiro | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | node | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | nvm | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | obs | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | obsidian | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | ollama | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | opendeck | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | openlogi | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | openrgb | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | orca | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | php | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | pnpm | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | segunda execução | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | spotify | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | starship | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | steam | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | tailscale | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | update | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | vlc | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | vscode | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | warp | ✅ passou |  |
| Pop!_OS | 26.04 | amd64 | iso | zsh | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | bun | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | composer | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | docker | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | eza | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | git | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | node | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | nvm | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | php | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | pnpm | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | recuperação de falhas | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | starship | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | container | zsh | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | 1password | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | btop | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | bun | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | chrome | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | claude | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | composer | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | cursor | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | discord | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | docker | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | eza | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | firacode | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | flameshot | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | fonts | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | git | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | inkscape | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | insomnia | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | kiro | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | node | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | nvm | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | obs | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | obsidian | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | ollama | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | opendeck | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | openlogi | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | openrgb | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | orca | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | php | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | pnpm | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | segunda execução | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | spotify | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | starship | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | steam | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | tailscale | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | update | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | vlc | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | vscode | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | warp | ✅ passou |  |
| Ubuntu | 26.04 | amd64 | vm | zsh | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | bun | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | composer | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | docker | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | eza | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | git | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | node | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | nvm | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | php | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | pnpm | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | recuperação de falhas | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | starship | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | container | zsh | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | 1password | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | btop | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | bun | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | chrome | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | claude | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | composer | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | cursor | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | discord | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | docker | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | eza | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | firacode | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | flameshot | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | fonts | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | git | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | inkscape | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | insomnia | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | kiro | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | node | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | nvm | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | obs | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | obsidian | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | ollama | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | opendeck | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | openlogi | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | openrgb | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | orca | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | php | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | pnpm | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | segunda execução | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | spotify | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | starship | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | steam | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | tailscale | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | update | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | vlc | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | vscode | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | warp | ✅ passou |  |
| Ubuntu | 26.10 | amd64 | vm | zsh | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | 1password | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | btop | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | bun | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | chrome | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | claude | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | composer | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | cursor | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | discord | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | docker | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | eza | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | firacode | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | flameshot | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | fonts | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | git | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | inkscape | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | insomnia | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | kiro | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | node | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | nvm | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | obs | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | obsidian | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | ollama | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | opendeck | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | openlogi | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | openrgb | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | orca | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | php | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | pnpm | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | segunda execução | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | spotify | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | starship | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | steam | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | tailscale | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | update | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | vlc | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | vscode | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | warp | ✅ passou |  |
| Zorin OS | 18 | amd64 | iso | zsh | ✅ passou |  |
