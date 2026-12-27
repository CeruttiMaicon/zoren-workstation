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

# O Debian 13 e a base Ubuntu 24.04 (Zorin) não têm o pacote: lá vêm os .deb
# oficiais do projeto, com versão fixa e hash conferido. O OpenRGB depende de um
# fork do hidapi, que vai junto.
OPENRGB_RELEASES="https://codeberg.org/OpenRGB"

# Preenche OPENRGB_DEBS ("hash url") para o sistema atual.
openrgb_debs() {
  local build hidraw libusb app
  local hidapi="$OPENRGB_RELEASES/hidapi-hotplug/releases/download/hidapi-hotplug-0.15.0"
  case "$DISTRO_BASE:$DISTRO_CODENAME" in
    debian:trixie)
      build=trixie
      hidraw=4c12ad429aad50b6e38ff7a04be37268a2401b76884d4067f70ed9df37ebbd2d
      libusb=ff4c563d396a80acd876454bf831af3e6578e4bd1d0b5b47990f75e6577450a6
      app=45d1ecf6a5d7b8e309ec6edd45a5759eac4eff14101ed210a87b88d121747d25
      ;;
    ubuntu:noble)
      # O pacote feito para o Debian 12 instala na base 24.04.
      build=bookworm
      hidraw=d0de851e65fac5943fb64a65f6098d3087fec164fbdfcdf9705a3aeee7205ebd
      libusb=bbb50b314332b9f47fb91f630725e0005fb4338daef9426240d9c273f7f96dac
      app=c97c28deb7e5ed3336f5483ce1e4b708326165d1a0655d53c6d9941301617417
      ;;
    *) return 1 ;;
  esac
  OPENRGB_DEBS=(
    "$hidraw $hidapi/libhidapi-hotplug-hidraw0_0.15.0-1_${build}_amd64.deb"
    "$libusb $hidapi/libhidapi-hotplug-libusb0_0.15.0-1_${build}_amd64.deb"
    "$app $OPENRGB_RELEASES/OpenRGB/releases/download/release_1.1/openrgb_1.1_amd64_${build}_8e16de2.deb"
  )
}

install_openrgb() {
  if pkg_has_candidate openrgb; then
    pkg_install openrgb
    return
  fi
  local OPENRGB_DEBS=()
  openrgb_debs || {
    log_error "Sem pacote do OpenRGB para este sistema."
    return 1
  }
  require_arch amd64 || return 1
  local entry tmp files=()
  if is_dry; then
    for entry in "${OPENRGB_DEBS[@]}"; do log_dry "baixar ${entry#* }"; done
    return 0
  fi
  tmp="$(mktemp -d "$RUN_DIR/openrgb.XXXXXX")"
  # O apt lê o .deb como o usuário "_apt".
  chmod 755 "$tmp"
  for entry in "${OPENRGB_DEBS[@]}"; do
    files+=("$tmp/${entry##*/}")
    download "${entry#* }" "$tmp/${entry##*/}"
    printf '%s  %s\n' "${entry%% *}" "$tmp/${entry##*/}" | sha256sum -c --quiet - || {
      log_error "Hash de ${entry##*/} não confere — abortando por segurança."
      return 1
    }
  done
  run_sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "${files[@]}"
}

validate_openrgb() { command_exists openrgb; }
