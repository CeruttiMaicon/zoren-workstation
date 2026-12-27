#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo chrome-login — abre o Chrome e espera o login na conta Google.
# Não entrar na conta não é falha: vira um passo manual no relatório, para não
# bloquear quem depende dele (vscode-sync).

module_register chrome-login label="Google Chrome: login" category="Início" parent="chrome" deps="chrome" \
  desc="Abre o Chrome para entrar na conta Google e, depois, no GitHub"

CHROME_STATE="$HOME/.config/google-chrome/Local State"

chrome_signed_in() {
  [[ -r "$CHROME_STATE" ]] &&
    jq -e 'any(.profile.info_cache[]?; (.user_name // "") != "")' "$CHROME_STATE" >/dev/null 2>&1
}

installed_chrome_login() { chrome_signed_in; }

install_chrome_login() {
  open_app google-chrome
  ui_pause "Passo manual no Google Chrome:

  1. Clique no ícone de perfil, no canto superior direito.
  2. Entre com a sua conta Google e ative a sincronização.

Depois clique em OK: a página de login do GitHub abre em seguida."

  open_app google-chrome https://github.com/login
  ui_pause "Passo manual no GitHub:

  Entre na sua conta na aba que abriu no Chrome.

Depois clique em OK."
}

validate_chrome_login() {
  chrome_signed_in || add_note "Chrome: entre na sua conta Google para sincronizar."
}
