#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo zsh — zsh + Oh My Zsh + plugins, e define zsh como shell padrão.

module_register zsh label="ZSH" category="Shell" deps="base" cmd="zsh" \
  desc="zsh, Oh My Zsh, autosuggestions e syntax-highlighting"

OMZ_DIR="$HOME/.oh-my-zsh"
OMZ_CUSTOM="${ZSH_CUSTOM:-$OMZ_DIR/custom}"
ZSH_PLUGIN_LIST="git sudo zsh-autosuggestions zsh-syntax-highlighting"

# "Instalado" = zsh + Oh My Zsh + plugins presentes.
installed_zsh() {
  command_exists zsh && [[ -d "$OMZ_DIR" ]] &&
    [[ -d "$OMZ_CUSTOM/plugins/zsh-autosuggestions" ]] &&
    [[ -d "$OMZ_CUSTOM/plugins/zsh-syntax-highlighting" ]]
}

install_zsh() {
  pkg_install zsh

  if [[ ! -d "$OMZ_DIR" ]]; then
    # KEEP_ZSHRC=no gera um .zshrc novo do template (o antigo vira .pre-oh-my-zsh).
    run_sh "RUNZSH=no CHSH=no sh -c \"\$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)\""
  fi

  git_clone_or_update "$OMZ_CUSTOM/plugins/zsh-autosuggestions" \
    https://github.com/zsh-users/zsh-autosuggestions
  git_clone_or_update "$OMZ_CUSTOM/plugins/zsh-syntax-highlighting" \
    https://github.com/zsh-users/zsh-syntax-highlighting.git

  # Atualiza a lista de plugins do ~/.zshrc (backup em .zshrc.zoren.bak)
  if ! is_dry && [[ -f "$HOME/.zshrc" ]]; then
    if grep -q '^plugins=' "$HOME/.zshrc"; then
      sed -i.zoren.bak "s/^plugins=.*/plugins=($ZSH_PLUGIN_LIST)/" "$HOME/.zshrc"
    else
      echo "plugins=($ZSH_PLUGIN_LIST)" >>"$HOME/.zshrc"
    fi
  else
    log_dry "definir plugins=($ZSH_PLUGIN_LIST) em ~/.zshrc"
  fi

  # O .zshrc foi (re)criado acima: reinstala o gancho dos snippets dos módulos.
  shell_hook_install

  # Shell padrão
  if [[ "${SHELL:-}" != */zsh ]]; then
    run_sudo chsh -s "$(command -v zsh || echo /usr/bin/zsh)" "${USER:-$(id -un)}"
  fi
  add_note "ZSH: feche o terminal e abra novamente (ou faça logout/login) para usar o zsh como shell padrão."
}

validate_zsh() {
  zsh --version >/dev/null && [[ -d "$OMZ_DIR" ]] &&
    grep -q "zsh-autosuggestions" "$HOME/.zshrc" &&
    grep -qF '# >>> zoren-workstation >>>' "$HOME/.zshrc"
}
