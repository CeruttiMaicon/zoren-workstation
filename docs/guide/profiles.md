# Perfis

Um perfil é só uma lista de módulos pré-marcados. Você ainda pode ajustar no checklist.

| Perfil (`--profile`) | Módulos |
|---|---|
| `laravel` — Laravel | docker, php, composer, node, bun, git, zsh, starship, cursor, chrome |
| `essencial` — Essencial | 1Password + SSH, Chrome e Spotify (com logins), Docker, Git, nvm, Node, ZSH, Starship, ZshMap + extras |
| `projetos` — Projetos | 1Password + SSH, Docker, Git, nvm, Node, pnpm, ZSH, ZshMap, clonar e configurar os projetos |
| `gaming` — Gaming | steam, chrome, discord, openrgb |
| `zoren-full` — Pós-formatação completa | tudo da lista pessoal: 1Password + SSH, zsh + ZshMap, apps, fontes, Docker, VS Code Sync, OpenDeck, OpenLogi, Obsidian o dock e os atalhos do GNOME, apps ao iniciar o perfil do OpenLogi, logins guiados e Ollama |
| *Personalizado* | nada marcado — escolha tudo |

::: tip Dependências
`composer` depende de `php`; `node` depende de `nvm`; `starship` depende de `zsh`.
Elas entram automaticamente e o instalador avisa.
:::

## Criar o seu perfil

Crie `profiles/meu-perfil.conf`:

```bash
PROFILE_NAME="Meu perfil"
PROFILE_DESC="O que ele faz, em uma linha"
PROFILE_MODULES=(git docker node zsh starship)
```

Ele aparece no menu e em `./install.sh --list-profiles` automaticamente.
