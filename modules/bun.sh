#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo bun — runtime/bundler JavaScript.

module_register bun label="Bun" category="Dev" deps="base" cmd="bun" \
  desc="Runtime e gerenciador de pacotes JavaScript"

install_bun() {
  run_sh "curl -fsSL https://bun.sh/install | bash"
  shell_snippet bun <<'EOF'
export BUN_INSTALL="$HOME/.bun"
case ":$PATH:" in *":$BUN_INSTALL/bin:"*) ;; *) export PATH="$BUN_INSTALL/bin:$PATH" ;; esac
EOF
}

validate_bun() { PATH="$HOME/.bun/bin:$PATH" bun --version >/dev/null; }
