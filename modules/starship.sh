#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos starship e eza.

module_register starship label="Starship" category="Shell" parent="zsh" deps="zsh" cmd="starship" \
  desc="Prompt rápido e configurável (config versionada no zshmap-extras, se existir)"

STARSHIP_DEST="$HOME/.config/starship.toml"
STARSHIP_EXTRAS_SRC="${ZOREN_PROJECTS_DIR:-$HOME/Projects}/zshmap-extras/starship.toml"

starship_uses_extras() {
  [[ -L "$STARSHIP_DEST" && "$(readlink "$STARSHIP_DEST")" == "$STARSHIP_EXTRAS_SRC" ]]
}

# Liga a configuração versionada nos extras, se existir. Chamado aqui e pelo
# zshmap: no checklist o Starship roda antes de os extras serem clonados.
starship_use_extras() {
  [[ -f "$STARSHIP_EXTRAS_SRC" ]] || return 0
  starship_uses_extras && return 0
  if [[ -f "$STARSHIP_DEST" && ! -L "$STARSHIP_DEST" ]]; then
    run cp -a "$STARSHIP_DEST" "$STARSHIP_DEST.bak.$(date +%Y%m%d%H%M%S)"
  fi
  ensure_dir "${STARSHIP_DEST%/*}"
  run ln -sfn "$STARSHIP_EXTRAS_SRC" "$STARSHIP_DEST"
}

# Instalado só se também estiver usando a configuração dos extras (quando há).
installed_starship() {
  command_exists starship && { [[ ! -f "$STARSHIP_EXTRAS_SRC" ]] || starship_uses_extras; }
}

install_starship() {
  run_sh "curl -fsSL https://starship.rs/install.sh | $SUDO sh -s -- -y"

  ensure_dir "$HOME/.config"
  starship_use_extras
  if [[ ! -e "$STARSHIP_DEST" ]]; then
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
