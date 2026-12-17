#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos starship e eza.

module_register starship label="Starship" category="Shell" deps="zsh" cmd="starship" \
  desc="Prompt rápido e configurável (config versionada no zshmap-extras, se existir)"

STARSHIP_DEST="$HOME/.config/starship.toml"
STARSHIP_EXTRAS_SRC="$HOME/Projects/zshmap-extras/starship.toml"

install_starship() {
  run_sh "curl -fsSL https://starship.rs/install.sh | $SUDO sh -s -- -y"

  ensure_dir "$HOME/.config"
  if [[ -f "$STARSHIP_EXTRAS_SRC" ]]; then
    # Mesmo comportamento do script antigo: symlink para o arquivo versionado.
    is_dry || { [[ -f "$STARSHIP_DEST" && ! -L "$STARSHIP_DEST" ]] && cp -a "$STARSHIP_DEST" "$STARSHIP_DEST.bak.$(date +%Y%m%d%H%M%S)"; }
    run ln -sfn "$STARSHIP_EXTRAS_SRC" "$STARSHIP_DEST"
  elif [[ ! -e "$STARSHIP_DEST" ]]; then
    run cp "$ZOREN_ROOT/configs/starship.toml" "$STARSHIP_DEST"
  fi

  shell_snippet starship <<'EOF'
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
if command -v starship >/dev/null 2>&1; then
  if [ -n "${ZSH_VERSION:-}" ]; then eval "$(starship init zsh)"
  elif [ -n "${BASH_VERSION:-}" ]; then eval "$(starship init bash)"
  fi
fi
EOF
}

validate_starship() { starship --version >/dev/null && [[ -e "$STARSHIP_DEST" ]]; }

# --- eza -------------------------------------------------------------------
module_register eza label="eza" category="Shell" deps="base" cmd="eza" \
  desc="ls moderno com ícones (aliases ls/ll/la/lt)"

install_eza() {
  if pkg_has_candidate eza; then
    pkg_install eza
  else
    pkg_add_repo gierens "https://raw.githubusercontent.com/eza-community/eza/main/deb.asc" \
      "deb [signed-by=@KEYRING@] http://deb.gierens.de stable main"
    pkg_install eza
  fi
  shell_snippet eza <<'EOF'
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -l --icons --git --group-directories-first'
  alias la='eza -la --icons --git --group-directories-first'
  alias lt='eza --tree --level=2 --icons'
fi
EOF
}

validate_eza() { eza --version >/dev/null; }
