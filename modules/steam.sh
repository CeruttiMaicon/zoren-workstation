#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos de gaming: steam, discord, openrgb.

module_register steam label="Steam" category="Games" deps="base" cmd="steam" \
  desc="Steam (habilita arquitetura i386 e multiverse)"

install_steam() {
  run_sudo dpkg --add-architecture i386
  [[ "$DISTRO_BASE" == ubuntu ]] && run_sudo add-apt-repository -y multiverse
  pkg_update force
  if pkg_has_candidate steam-installer || is_dry; then
    pkg_install steam-installer
  else
    install_deb_from_url "https://repo.steampowered.com/steam/archive/stable/steam_latest.deb" steam.deb
  fi
}

validate_steam() { command_exists steam; }

# --- discord ---------------------------------------------------------------
module_register discord label="Discord" category="Games" deps="base" cmd="discord" \
  desc="Discord (.deb oficial)"

install_discord() {
  install_deb_from_url "https://discord.com/api/download?platform=linux&format=deb" discord.deb
}

validate_discord() { command_exists discord; }

# --- openrgb ---------------------------------------------------------------
module_register openrgb label="OpenRGB" category="Games" deps="base" cmd="openrgb" \
  desc="Controle de iluminação RGB (inclui regras udev)"

install_openrgb() { pkg_install openrgb; }
validate_openrgb() { command_exists openrgb; }
