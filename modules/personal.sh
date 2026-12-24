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

# --- projects --------------------------------------------------------------
module_register projects label="Clonar meus projetos (extras)" category="Projetos" deps="zshmap" \
  desc="Roda workstation/projects.sh do zshmap-extras, se existir"

install_projects() {
  local extras="$PROJECTS_DIR/zshmap-extras"
  local script="${ZOREN_PROJECTS_SETUP:-$extras/workstation/projects.sh}"
  # Extras já clonados antes podem estar desatualizados.
  if [[ -d "$extras/.git" ]]; then
    run git -C "$extras" pull --ff-only || log_warn "Não foi possível atualizar os extras."
  fi
  if [[ ! -f "$script" ]] && ! is_dry; then
    return "$RC_NOT_APPLICABLE"
  fi
  run bash "$script"
}

validate_projects() { true; }
