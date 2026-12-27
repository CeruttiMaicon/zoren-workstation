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
  if is_dry; then
    log_dry "bash $script"; return 0
  fi
  [[ -f "$script" ]] || return "$RC_NOT_APPLICABLE"
  if ui_can_ask; then
    # Direto no terminal, para a barra de progresso aparecer.
    log_cmd "bash $script"
    bash "$script" </dev/tty >/dev/tty 2>&1
  else
    run bash "$script"
  fi
}

validate_projects() { true; }

# --- projects-start --------------------------------------------------------
module_register projects-start label="Configurar os projetos (start)" category="Projetos" parent="projects" \
  deps="projects docker nvm pnpm" \
  desc="Roda o start de cada projeto (workstation/start-projects.sh dos extras)"

install_projects_start() {
  local script="${ZOREN_START_SETUP:-$PROJECTS_DIR/zshmap-extras/workstation/start-projects.sh}"
  if is_dry; then
    log_dry "bash $script"; return 0
  fi
  [[ -f "$script" ]] || return "$RC_NOT_APPLICABLE"
  if ! ui_can_ask; then
    add_note "Projetos: rode \`bash $script\` num terminal para configurá-los."
    return "$RC_NOT_APPLICABLE"
  fi
  # Os scripts dos projetos fazem perguntas: falam direto com o terminal.
  log_cmd "bash $script"
  local summary="$HOME/.zoren-workstation/logs/projects/resultado.tsv" rc=0
  rm -f "$summary"
  bash "$script" </dev/tty >/dev/tty 2>&1 || rc=$?
  report_project_failures "$summary"
  return "$rc"
}

# A saída do script vai direto para o terminal: sem isto, o log só diria que o
# passo falhou, sem dizer em qual projeto. O conteúdo dos logs dos projetos não é
# copiado, porque pode ter senhas.
report_project_failures() {
  local status name stage
  [[ -r "$1" ]] || return 0
  while IFS=$'\t' read -r status name stage; do
    [[ "$status" == falha ]] || continue
    log_error "Projeto $name falhou em: $stage (log: $(dirname "$1")/$name.log)"
    add_note "Projeto $name falhou em: $stage. Veja $(dirname "$1")/$name.log"
  done <"$1"
}

validate_projects_start() { true; }
