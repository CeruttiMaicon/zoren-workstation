#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo personal — o conteúdo pessoal fica no zshmap-extras, não aqui.
# Só roda se o repositório de extras tiver um workstation/setup.sh.

module_register personal label="Arquivos pessoais (extras)" category="Aparência" deps="zshmap" \
  desc="Roda workstation/setup.sh do zshmap-extras, se existir"

install_personal() {
  local setup="${ZOREN_PERSONAL_SETUP:-$PROJECTS_DIR/zshmap-extras/workstation/setup.sh}"
  # Na simulação o repositório pode ainda não ter sido clonado.
  if [[ ! -f "$setup" ]] && ! is_dry; then
    return "$RC_NOT_APPLICABLE"
  fi
  run bash "$setup"
}

validate_personal() { true; }
