#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos nvm, node e pnpm.

NVM_VERSION="${ZOREN_NVM_VERSION:-v0.42.0}"
NODE_VERSION="${ZOREN_NODE_VERSION:-26.15.0}"
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

# Executa um comando com o nvm carregado.   with_nvm nvm install 22
with_nvm() {
  bash -c 'source "$NVM_DIR/nvm.sh" && "$@"' _ "$@"
}

module_register nvm label="nvm" category="Dev" deps="base" \
  desc="Node Version Manager"

installed_nvm() { [[ -s "$NVM_DIR/nvm.sh" ]]; }

install_nvm() {
  # PROFILE=/dev/null: o instalador não mexe nos rc files; o snippet abaixo faz isso.
  run_sh "curl -fsSL --retry 3 --retry-delay 5 https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh | PROFILE=/dev/null bash"
  shell_snippet nvm <<'EOF'
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && [ -n "${BASH_VERSION:-}" ] && . "$NVM_DIR/bash_completion"
EOF
}

validate_nvm() { with_nvm nvm --version >/dev/null; }

# --- node ------------------------------------------------------------------
module_register node label="Node.js" category="Dev" deps="nvm" \
  desc="Node.js $NODE_VERSION via nvm (altere com ZOREN_NODE_VERSION)"

installed_node() {
  [[ -s "$NVM_DIR/nvm.sh" ]] && with_nvm nvm ls "$NODE_VERSION" 2>/dev/null | grep "v$NODE_VERSION" >/dev/null
}

install_node() {
  run with_nvm nvm install "$NODE_VERSION"
  run with_nvm nvm alias default "$NODE_VERSION"
}

validate_node() {
  with_nvm nvm use "$NODE_VERSION" >/dev/null && with_nvm node --version | grep "$NODE_VERSION" >/dev/null
}

# --- pnpm ------------------------------------------------------------------
module_register pnpm label="pnpm" category="Dev" deps="base" cmd="pnpm" \
  desc="Gerenciador de pacotes rápido para Node"

install_pnpm() {
  run_sh "curl -fsSL https://get.pnpm.io/install.sh | sh -"
  # O pnpm 11+ fica em $PNPM_HOME/bin; versões anteriores, direto em $PNPM_HOME.
  shell_snippet pnpm <<'EOF'
# pnpm 11+ falha com scripts de build não aprovados; como no pnpm 10, só avisa.
export pnpm_config_strict_dep_builds=false
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH" ;;
esac
EOF
}

validate_pnpm() {
  PATH="$HOME/.local/share/pnpm/bin:$HOME/.local/share/pnpm:$PATH" pnpm --version >/dev/null
}
