#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo base — pacotes que quase todos os outros módulos assumem existir.
# Adicionado automaticamente por qualquer módulo que declare deps="base".

module_register base label="Pacotes base" category="Sistema" hidden=1 \
  desc="curl, gnupg, unzip, jq, build-essential"

BASE_PACKAGES=(ca-certificates curl wget gnupg unzip zip jq build-essential apt-transport-https software-properties-common lsb-release)

installed_base() { pkgs_installed "${BASE_PACKAGES[@]}"; }
install_base()   { pkg_update; pkg_install "${BASE_PACKAGES[@]}"; }
validate_base()  { command_exists curl && command_exists gpg && command_exists jq; }

# --- update: apt update + full-upgrade (opcional, sempre executa) ----------
module_register update label="Atualizar sistema" category="Sistema" deps="base" \
  desc="apt update && apt full-upgrade"

installed_update() { return 1; }   # sempre roda quando selecionado
install_update() {
  pkg_update force
  run_sudo env DEBIAN_FRONTEND=noninteractive apt-get full-upgrade -y
}
validate_update() { true; }
