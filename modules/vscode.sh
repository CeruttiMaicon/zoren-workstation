#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo vscode — Visual Studio Code pelo repositório oficial da Microsoft.

module_register vscode label="VS Code" category="Editores" deps="base" cmd="code" \
  desc="Visual Studio Code (repositório oficial)"

# O verificador de assinaturas das extensões (e o Copilot) carrega o OpenSSL 3 em
# tempo de execução, e o pacote do VS Code não declara isso. Onde só vem o
# OpenSSL 4 (Ubuntu 26.10), nenhuma extensão instala. O 3 convive com o 4.
# Sem candidato (bases antigas, que já trazem o libssl3), não há o que fazer.
VSCODE_OPENSSL_PKG="libssl3t64"

installed_vscode() {
  command_exists code || return 1
  pkg_is_installed "$VSCODE_OPENSSL_PKG" || ! pkg_has_candidate "$VSCODE_OPENSSL_PKG"
}

install_vscode() {
  if pkg_has_candidate "$VSCODE_OPENSSL_PKG" || is_dry; then
    pkg_install "$VSCODE_OPENSSL_PKG"
  fi
  pkg_add_repo vscode "https://packages.microsoft.com/keys/microsoft.asc" \
    "deb [arch=amd64,arm64,armhf signed-by=@KEYRING@] https://packages.microsoft.com/repos/code stable main"
  pkg_install code
}

validate_vscode() { code --version >/dev/null; }

# --- vscode-sync -----------------------------------------------------------
# O login é interativo: o script abre o VS Code e espera você ligar o
# Settings Sync, que traz extensões, atalhos e configurações.
module_register vscode-sync label="VS Code: Settings Sync" category="Editores" parent="vscode" deps="vscode chrome-login" \
  desc="Abre o VS Code para entrar na conta e baixar suas configurações"

VSCODE_SYNC_DIR="$HOME/.config/Code/User/sync"

installed_vscode_sync() { [[ -d "$VSCODE_SYNC_DIR" ]]; }

install_vscode_sync() {
  if ! is_dry; then
    if ! ui_can_ask; then
      add_note "VS Code: ligue o Settings Sync para baixar suas configurações."
      return "$RC_NOT_APPLICABLE"
    fi
    # O login abre no navegador padrão: garante que seja o Chrome.
    run xdg-settings set default-web-browser google-chrome.desktop ||
      log_warn "Não consegui definir o Chrome como navegador padrão."
  fi
  open_app code
  ui_pause "Passo manual no VS Code:

  1. Clique no ícone de conta, no canto inferior esquerdo.
  2. \"Backup and Sync Settings\" → entre com a mesma conta de sempre.
  3. Se perguntar sobre conflito, escolha \"Replace Local\".
  4. Espere as extensões terminarem de baixar.

Depois clique em OK."
}

validate_vscode_sync() { installed_vscode_sync; }
