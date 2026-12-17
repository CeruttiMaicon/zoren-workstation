# Roadmap e melhorias futuras

A arquitetura já deixa o caminho aberto para tudo abaixo.

| Ideia | Como encaixa |
|---|---|
| **Modo silencioso** | ✅ `--yes --profile/--modules` (já existe) |
| **Arquivo de configuração** | Hoje: `~/.zoren-workstation/config.env`. Próximo: `zoren.yml`/`zoren.json` lido em `main()` (com `yq`/`jq`) que preenche `SELECTED` e variáveis `ZOREN_*`. `--config <arquivo ou url>` |
| **Autoinstall (Ubuntu YAML)** | Chamar `curl … \| bash -s -- -y --profile X` em `late-commands`/`user-data` |
| **Atualização de módulos** | `--update`: percorrer módulos instalados e chamar `update_<id>` opcional (padrão: `apt upgrade` do pacote) |
| **Instalação remota** | `ssh host 'curl … \| bash -s -- -y …'` já funciona; adicionar `--host` e inventário |
| **Dotfiles** | Apontar `~/.zoren-workstation/shell.d` para o seu repositório; módulo `dotfiles` com `git clone` + `stow`/`chezmoi` |
| **GitHub Releases** | Publicar tarball + `SHA256SUMS`; bootstrap baixa `releases/latest` e confere o hash; `ZOREN_REF=v1.2.0` já fixa versão |
| **Outras distros** | Implementar `pkg_*` para dnf/pacman em `lib/system.sh` |
| **Desinstalar** | `remove_<id>` opcional + `--remove` |
| **Snapshot do que foi feito** | Exportar o relatório em JSON (`--report json`) |
| **Teste em contêiner** | CI rodando `install.sh -y` em Docker `ubuntu:LTS` e `debian:stable` |
| **Assinatura** | Assinar releases (minisign/cosign) e verificar no bootstrap |
