#!/usr/bin/env bash
# shellcheck shell=bash
# lib/ui.sh — interface em terminal (Whiptail, com fallback para texto puro).
#
# Funciona também via `curl | bash`: a entrada vem sempre de /dev/tty, nunca
# do stdin (que, nesse caso, é o próprio script).

UI_TITLE="Zoren Workstation"

# Testa o stderr, não o stdout: ui_menu, ui_checklist e ui_input devolvem a
# resposta pelo stdout e são chamadas dentro de $(...), onde ele é um pipe.
ui_has_tty() { [[ -t 2 && -r /dev/tty ]]; }

ui_use_whiptail() {
  [[ "${NO_UI:-0}" != 1 ]] && command_exists whiptail && ui_has_tty
}

# Sem terminal (CI, pipe) não há como perguntar: as funções devolvem o padrão.
ui_can_ask() { [[ "${ASSUME_YES:-0}" != 1 ]] && ui_has_tty; }

ui_banner() {
  printf '%s\n' "${C_BOLD}${C_CYAN}"
  cat <<'EOF'
╔════════════════════════════════╗
║   Zoren Workstation Setup      ║
╚════════════════════════════════╝
EOF
  printf '%s' "${C_RESET}"
}

_ui_dims() {
  local rows cols
  read -r rows cols < <(stty size 2>/dev/null </dev/tty || echo "24 80")
  UI_ROWS=$(( rows > 8 ? rows : 24 )); UI_COLS=$(( cols > 20 ? cols : 80 ))
  (( UI_COLS > 100 )) && UI_COLS=100
  return 0
}

# ui_msg <texto>
ui_msg() {
  ui_can_ask || { printf '%s\n' "$1"; return 0; }
  if ui_use_whiptail; then
    _ui_dims
    whiptail --title "$UI_TITLE" --msgbox "$1" $(( UI_ROWS - 6 )) "$UI_COLS" </dev/tty >/dev/tty
  else
    printf '\n%s\n' "$1" >/dev/tty; read -r -p "[Enter para continuar] " _ </dev/tty
  fi
}

# ui_yesno <texto> [padrão: y|n] — retorna 0 para sim.
ui_yesno() {
  local default=${2:-y}
  ui_can_ask || { [[ "${ASSUME_YES:-0}" == 1 || "$default" == y ]]; return; }
  if ui_use_whiptail; then
    local opt=(); [[ "$default" == n ]] && opt=(--defaultno)
    _ui_dims
    whiptail --title "$UI_TITLE" "${opt[@]}" --yes-button "Sim" --no-button "Não" \
      --yesno "$1" $(( UI_ROWS - 6 )) "$UI_COLS" </dev/tty >/dev/tty
  else
    local ans hint="[S/n]"; [[ "$default" == n ]] && hint="[s/N]"
    read -r -p "$1 $hint " ans </dev/tty
    case "${ans:-$default}" in [sSyY]*) return 0 ;; *) return 1 ;; esac
  fi
}

# ui_input <pergunta> [padrão] → imprime a resposta.
ui_input() {
  local prompt=$1 default=${2:-} ans
  ui_can_ask || { printf '%s' "$default"; return 0; }
  if ui_use_whiptail; then
    ans="$(whiptail --title "$UI_TITLE" --inputbox "$prompt" 10 "$(( ${UI_COLS:-70} ))" "$default" 3>&1 1>&2 2>&3 </dev/tty)" || ans="$default"
  else
    read -r -p "$prompt [$default]: " ans </dev/tty
  fi
  printf '%s' "${ans:-$default}"
}

# Pausa para o usuário fazer algo fora do script (ex.: ativar agente SSH).
ui_pause() {
  is_dry && { log_dry "pausa: $1"; return 0; }
  ui_can_ask || { log_warn "Passo manual (modo não interativo): $1"; return 0; }
  ui_msg "$1"
}

# ui_menu <título> <id|rótulo>... → imprime o id escolhido (vazio = cancelou)
ui_menu() {
  local text=$1; shift
  local items=() entry id label n=1 choice
  if ui_use_whiptail; then
    for entry in "$@"; do items+=("${entry%%|*}" "${entry#*|}"); done
    _ui_dims
    whiptail --title "$UI_TITLE" --cancel-button "Sair" --menu "$text" \
      $(( UI_ROWS - 4 )) "$UI_COLS" $(( UI_ROWS - 12 )) "${items[@]}" 3>&1 1>&2 2>&3 </dev/tty
  else
    printf '\n%s\n\n' "$text" >/dev/tty
    for entry in "$@"; do
      printf '  %d) %s\n' "$n" "${entry#*|}" >/dev/tty; n=$((n + 1))
    done
    read -r -p "Opção: " choice </dev/tty
    [[ "$choice" =~ ^[0-9]+$ ]] || return 1
    entry="${!choice:-}"; [[ -n "$entry" ]] || return 1
    id="${entry%%|*}"; label="${entry#*|}"; : "$label"
    printf '%s' "$id"
  fi
}

# ui_checklist <texto> <id|rótulo|on/off>... → imprime os ids marcados (um por linha)
ui_checklist() {
  local text=$1; shift
  local items=() entry id rest label state n=1 answer
  if ui_use_whiptail; then
    for entry in "$@"; do
      id="${entry%%|*}"; rest="${entry#*|}"; label="${rest%|*}"; state="${rest##*|}"
      items+=("$id" "$label" "${state^^}")
    done
    _ui_dims
    whiptail --title "$UI_TITLE" --separate-output --scrolltext \
      --ok-button "Instalar" --cancel-button "Voltar" \
      --checklist "$text\n(Espaço marca/desmarca, Enter confirma)" \
      $(( UI_ROWS - 2 )) "$UI_COLS" $(( UI_ROWS - 10 )) "${items[@]}" 3>&1 1>&2 2>&3 </dev/tty
  else
    local -a ids=() states=() labels=()
    for entry in "$@"; do
      ids+=("${entry%%|*}"); rest="${entry#*|}"; labels+=("${rest%|*}"); states+=("${rest##*|}")
    done
    while true; do
      printf '\n%s\n\n' "$text" >/dev/tty
      for ((n = 0; n < ${#ids[@]}; n++)); do
        printf '  %2d) [%s] %s\n' $((n + 1)) "$([[ ${states[n]} == on ]] && echo x || echo ' ')" "${labels[n]}" >/dev/tty
      done
      read -r -p "Números para alternar (ex.: 1 4 7), Enter para confirmar, q para voltar: " answer </dev/tty
      [[ "$answer" == q ]] && return 1
      [[ -z "$answer" ]] && break
      for n in $answer; do
        [[ "$n" =~ ^[0-9]+$ ]] && (( n >= 1 && n <= ${#ids[@]} )) || continue
        [[ ${states[n-1]} == on ]] && states[n-1]=off || states[n-1]=on
      done
    done
    for ((n = 0; n < ${#ids[@]}; n++)); do [[ ${states[n]} == on ]] && printf '%s\n' "${ids[n]}"; done
  fi
}
