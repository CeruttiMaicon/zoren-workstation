#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo base — pacotes que quase todos os outros módulos assumem existir.
# Adicionado automaticamente por qualquer módulo que declare deps="base".

module_register base label="Pacotes base" category="Sistema" hidden=1 \
  desc="curl, gnupg, unzip, jq, build-essential"

BASE_PACKAGES=(ca-certificates curl wget gnupg unzip zip jq build-essential apt-transport-https lsb-release)

# O "add-apt-repository" só é usado para PPAs, que são do Ubuntu; o pacote que o
# traz nem existe no Debian 13.
base_packages() {
  printf '%s\n' "${BASE_PACKAGES[@]}"
  [[ "$DISTRO_BASE" != ubuntu ]] || echo software-properties-common
}

installed_base() {
  local pkgs
  mapfile -t pkgs < <(base_packages)
  pkgs_installed "${pkgs[@]}"
}
install_base() {
  local pkgs
  mapfile -t pkgs < <(base_packages)
  pkg_update
  pkg_install "${pkgs[@]}"
}
validate_base() { command_exists curl && command_exists gpg && command_exists jq; }

# --- update: apt update + full-upgrade (opcional, sempre executa) ----------
module_register update label="Atualizar sistema" category="Sistema" deps="base" \
  desc="apt update && apt full-upgrade"

installed_update() { return 1; } # sempre roda quando selecionado
install_update() {
  pkg_update force
  run_sudo env DEBIAN_FRONTEND=noninteractive apt-get full-upgrade -y
}
validate_update() { true; }
