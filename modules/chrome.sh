#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos chrome e warp — apps instalados a partir de .deb oficiais.
# `apt-get install ./arquivo.deb` substitui `dpkg -i` + `apt --fix-broken install`.

module_register chrome label="Google Chrome" category="Início" deps="base" cmd="google-chrome" \
  desc="Navegador (.deb oficial; adiciona o repositório de atualização)"

install_chrome() {
  require_arch amd64 || return 1
  install_deb_from_url "https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb" chrome.deb
}

validate_chrome() { google-chrome --version >/dev/null; }

# --- warp ------------------------------------------------------------------
module_register warp label="Warp Terminal" category="Apps" deps="base" cmd="warp-terminal" \
  desc="Terminal com IA (.deb oficial)"

install_warp() {
  local pkg=deb
  [[ "$ARCH" == arm64 ]] && pkg=deb_arm64
  install_deb_from_url "https://app.warp.dev/download?package=$pkg" warp.deb
}

validate_warp() { command_exists warp-terminal; }
