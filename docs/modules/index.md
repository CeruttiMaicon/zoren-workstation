# Catálogo de módulos

<!-- GERADO por scripts/gen-modules-doc.sh — não edite à mão. -->

Use o **ID** em `--modules`. A coluna *Requer* mostra dependências que entram automaticamente.

| ID | Módulo | Categoria | Requer | Descrição |
|---|---|---|---|---|
| `1password` | 1Password | Início | `base` | App desktop + 1Password CLI (op) |
| `1password-ssh` | 1Password: agente SSH | Início | `1password`, `git` | Configura o agente SSH do 1Password e valida o acesso ao GitHub |
| `chrome` | Google Chrome | Início | `base` | Navegador (.deb oficial; adiciona o repositório de atualização) |
| `chrome-login` | Google Chrome: login | Início | `chrome` | Abre o Chrome para entrar na conta Google e, depois, no GitHub |
| `spotify` | Spotify | Início | `base` | Spotify (repositório oficial) |
| `spotify-login` | Spotify: login | Início | `chrome-login`, `spotify` | Abre o Spotify para você entrar na conta |
| `update` | Atualizar sistema | Sistema | `base` | apt update && apt full-upgrade |
| `bun` | Bun | Dev | `base` | Runtime e gerenciador de pacotes JavaScript |
| `composer` | Composer | Dev | `php` | Gerenciador de dependências do PHP (instalador oficial, com checagem de hash) |
| `docker` | Docker | Dev | `base` | Docker Engine, Buildx e Compose v2 |
| `git` | Git | Dev | `base` | Git e git-flow |
| `git-signing` | Git: assinatura 1Password | Dev | `git`, `1password-ssh` | Assina commits/tags com a chave SSH do 1Password |
| `insomnia` | Insomnia | Dev | `base` | Cliente de API (.deb oficial, última versão) |
| `node` | Node.js | Dev | `nvm` | Node.js 26.15.0 via nvm (altere com ZOREN_NODE_VERSION) |
| `php` | PHP | Dev | `base` | PHP, Composer e o instalador do Laravel (php.new) |
| `nvm` | nvm | Dev | `base` | Node Version Manager |
| `pnpm` | pnpm | Dev | `base` | Gerenciador de pacotes rápido para Node |
| `zsh` | ZSH | Shell | `base` | zsh, Oh My Zsh, autosuggestions e syntax-highlighting |
| `starship` | Starship | Shell | `zsh` | Prompt rápido e configurável (config versionada no zshmap-extras, se existir) |
| `zshmap` | ZshMap + extras | Shell | `git`, `zsh`, `1password-ssh` | Clona zsh-map e zshmap-extras em ~/Projects e cria ~/.zshmap.yml e gera o ~/.zprofile-auto |
| `btop` | btop | Shell | `base` | Monitor de processos e recursos no terminal |
| `eza` | eza | Shell | `base` | ls moderno com ícones (aliases ls/ll/la/lt) |
| `flameshot` | Flameshot | Apps | `base` | Capturas de tela com anotações |
| `inkscape` | Inkscape | Apps | `base` | Editor de gráficos vetoriais |
| `obs` | OBS Studio | Apps | `base` | Gravação e transmissão de tela (PPA oficial no Ubuntu), com FFmpeg |
| `obsidian` | Obsidian | Apps | `base` | Notas em Markdown (.deb oficial) |
| `opendeck` | OpenDeck | Apps | `base` | Controle de Stream Deck (nekename/OpenDeck) |
| `openlogi` | OpenLogi | Apps | `base` | Configuração de mouses e teclados Logitech (AprilNEA/OpenLogi) |
| `openlogi-config` | OpenLogi: perfil do mouse | Apps | `openlogi`, `gnome-shortcuts` | Botões, DPI e menu de ações do MX Master 3S (configs/openlogi.toml) |
| `tailscale` | Tailscale | Apps | `base` | VPN mesh (instalador oficial) |
| `vlc` | VLC (completo) | Apps | `base` | Player de vídeo com codecs extras, como player padrão de vídeos |
| `warp` | Warp Terminal | Apps | `base` | Terminal com IA (.deb oficial) |
| `warp-login` | Warp: login | Apps | `chrome-login`, `warp` | Abre o Warp Terminal para você entrar na conta |
| `claude` | Claude Code | Editores | `base` | Claude Code CLI (instalador oficial) |
| `cursor` | Cursor | Editores | `base` | Editor com IA (.deb oficial) |
| `kiro` | Kiro CLI | Editores | `base` | Kiro CLI (instalador oficial) |
| `orca` | Orca IDE | Editores | `base` | Orca IDE (stablyai/orca) — sempre a última release (.deb) |
| `orca-login` | Orca: login | Editores | `chrome-login`, `orca` | Abre o Orca IDE para você entrar na conta |
| `orca-voice` | Orca: voz (Whisper, 890MB) | Editores | `orca` | Modelo de ditado Whisper Large v3 Turbo, em português (opcional) |
| `vscode` | VS Code | Editores | `base` | Visual Studio Code (repositório oficial) |
| `vscode-sync` | VS Code: Settings Sync | Editores | `vscode`, `chrome-login` | Abre o VS Code para entrar na conta e baixar suas configurações |
| `personal` | Arquivos pessoais (extras) | Aparência | `zshmap` | Roda workstation/setup.sh do zshmap-extras, se existir |
| `firacode` | Fira Code | Aparência | `base` | Fonte Fira Code (pacote da distro) |
| `fonts` | Fontes (JetBrainsMono Nerd Font) | Aparência | `base` | Nerd Font para terminal (Mono) e editores; configura VS Code/Cursor |
| `gnome-shortcuts` | GNOME: atalhos de teclado | Aparência | `base` | Atalhos do Flameshot, OpenDeck e Warp Terminal |
| `gnome-dock` | GNOME: dock embaixo e atalhos | Aparência | `base` | Dock embaixo, oculto, ícones de 56px e atalhos fixados |
| `gnome-clock` | GNOME: relógio completo | Aparência | `base` | Dia da semana, data e segundos na barra superior |
| `autostart` | Iniciar com o computador | Aparência | `base` | Flameshot, OpenDeck e OpenLogi abrem junto com a sessão |
| `kde` | KDE: Konsole com Nerd Font | Aparência | `fonts` | Cria o perfil Zoren no Konsole (JetBrainsMono Nerd Font Mono) e o torna padrão |
| `discord` | Discord | Games | `base` | Discord (.deb oficial) |
| `discord-login` | Discord: login | Games | `chrome-login`, `discord` | Abre o Discord para você entrar na conta |
| `openrgb` | OpenRGB | Games | `base` | Controle de iluminação RGB (inclui regras udev) |
| `steam` | Steam | Games | `base` | Steam (habilita arquitetura i386 e multiverse) |
| `projects` | Clonar meus projetos (extras) | Projetos | `zshmap` | Roda workstation/projects.sh do zshmap-extras, se existir |
| `projects-start` | Configurar os projetos (start) | Projetos | `projects`, `docker`, `nvm`, `pnpm` | Roda o start de cada projeto (workstation/start-projects.sh dos extras) |
| `ollama` | Ollama | IA | `base` | Modelos de IA locais (instalador oficial) |
| `ollama-bge-m3` | Modelo bge-m3 (1GB) | IA | `ollama` | Embeddings para busca semântica (opcional) |
| `ollama-coder` | Modelo qwen3-coder:30b (18GB) | IA | `ollama` | Modelo para programação (opcional) |
| `ollama-qwen35` | Modelo qwen3.5:27b (17GB) | IA | `ollama` | Modelo padrão, uso geral |
| `ollama-qwen3` | Modelo qwen3:8b (5GB) | IA | `ollama` | Modelo menor e mais leve (opcional) |

::: info Módulo `base`
Instalado automaticamente antes de todos os outros: curl, wget, gnupg, unzip, zip, jq, build-essential e afins.
:::
