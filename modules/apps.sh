#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos de apps simples: spotify, tailscale, flameshot, inkscape.

# --- spotify ---------------------------------------------------------------
# A Spotify já rotacionou a chave do repositório; importamos as duas
# (a antiga é ignorada se a URL deixar de existir).
module_register spotify label="Spotify" category="Apps" deps="base" cmd="spotify" \
  desc="Spotify (repositório oficial)"

install_spotify() {
  pkg_add_repo spotify \
    "https://download.spotify.com/debian/pubkey_C85668DF69375001.gpg" \
    "deb [signed-by=@KEYRING@] https://repository.spotify.com stable non-free" \
    "https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.asc"
  pkg_install spotify-client
}

validate_spotify() { pkg_is_installed spotify-client; }

# --- tailscale -------------------------------------------------------------
module_register tailscale label="Tailscale" category="Apps" deps="base" cmd="tailscale" \
  desc="VPN mesh (instalador oficial)"

install_tailscale() {
  run_sh "curl -fsSL https://tailscale.com/install.sh | sh"
  add_note "Tailscale: rode \`sudo tailscale up\` para autenticar esta máquina."
}

validate_tailscale() { tailscale version >/dev/null; }

# --- flameshot -------------------------------------------------------------
module_register flameshot label="Flameshot" category="Apps" deps="base" cmd="flameshot" \
  desc="Capturas de tela com anotações"

install_flameshot()  { pkg_install flameshot; }
validate_flameshot() { command_exists flameshot; }

# --- inkscape --------------------------------------------------------------
module_register inkscape label="Inkscape" category="Apps" deps="base" cmd="inkscape" \
  desc="Editor de gráficos vetoriais"

install_inkscape()  { pkg_install inkscape; }
validate_inkscape() { command_exists inkscape; }
