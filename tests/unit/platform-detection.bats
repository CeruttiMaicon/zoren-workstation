#!/usr/bin/env bats
load helper

setup() { load_zoren; }

detect() {
  ZOREN_OS_RELEASE="$FIXTURES/distributions/$1" XDG_CURRENT_DESKTOP="${2:-}" detect_system
}

@test "Ubuntu: base, família e codinome" {
  detect ubuntu-24.04
  [ "$OS_ID" = ubuntu ]
  [ "$DISTRO_BASE" = ubuntu ]
  [ "$DISTRO_CODENAME" = noble ]
  [ "$DISTRO_LABEL" = "Ubuntu 24.04" ]
  system_is_supported
}

@test "Debian usa o próprio repositório" {
  detect debian-13
  [ "$DISTRO_BASE" = debian ]
  [ "$DISTRO_CODENAME" = trixie ]
  system_is_supported
}

@test "Linux Mint usa o codinome do Ubuntu, sem virar Ubuntu" {
  detect linuxmint-22
  [ "$OS_ID" = linuxmint ]
  [ "$DISTRO_BASE" = ubuntu ]
  [ "$DISTRO_CODENAME" = noble ]
  [ "$DISTRO_LABEL" = "Linux Mint 22" ]
}

@test "LMDE é base Debian e usa o codinome do Debian" {
  detect lmde-6
  [ "$DISTRO_BASE" = debian ]
  [ "$DISTRO_CODENAME" = bookworm ]
}

@test "Pop!_OS mantém o próprio nome" {
  detect pop-22.04
  [ "$OS_ID" = pop ]
  [ "$DISTRO_CODENAME" = jammy ]
  [ "$DISTRO_LABEL" = "Pop!_OS 22.04" ]
}

@test "Ubuntu com KDE é rotulado como Kubuntu" {
  detect ubuntu-24.04 KDE
  [ "$DISTRO_LABEL" = "Kubuntu 24.04" ]
}

@test "distribuição desconhecida não é suportada" {
  detect fedora-42
  ! system_is_supported
}

@test "os-release incompleto não é suportado" {
  detect incompleto
  ! system_is_supported
  [ -z "$DISTRO_CODENAME" ]
}

@test "os-release inexistente interrompe com mensagem" {
  bats_run detect nao-existe
  [ "$status" -ne 0 ]
  [[ "$output" == *"não encontrado"* ]]
}
