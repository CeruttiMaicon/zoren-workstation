#!/usr/bin/env bash
# shellcheck shell=bash
# lib/installer.sh — executa módulos isolando falhas e gera o relatório final.
#
# Contrato de um módulo <id> (hífens viram underscores nas funções):
#   install_<id>     instala (obrigatória). Pode retornar 10 = "não se aplica".
#   validate_<id>    confere o resultado (obrigatória). Retorno ≠ 0 = falha.
#   installed_<id>   já está instalado? (opcional; padrão: `cmd=` do registro)
#
# Cada install roda num SUBSHELL com `set -e`: o primeiro comando que falhar
# aborta aquele módulo — e só ele. O processo principal NÃO usa `set -e`
# justamente para continuar com os próximos módulos.

readonly RC_NOT_APPLICABLE=10

declare -gA RESULT=() DURATION=() REASON=()
declare -ga RUN_ORDER=()

module_is_installed() {
  local id=$1 fn
  fn="$(module_fn "$id")"
  if declare -F "installed_$fn" >/dev/null; then
    "installed_$fn"
  elif [[ -n "${MOD_CMD[$id]:-}" ]]; then
    bin_exists "${MOD_CMD[$id]}"
  else
    return 1
  fi
}

_module_dep_problem() {
  local id=$1 d
  for d in ${MOD_DEPS[$id]}; do
    case "${RESULT[$d]:-}" in failed | blocked)
      printf '%s' "$d"; return 0
      ;;
    esac
  done
  return 1
}

installer_run_module() {
  local id=$1 label="${MOD_LABEL[$1]}" fn start rc blocker
  fn="$(module_fn "$id")"
  start=$SECONDS
  RUN_ORDER+=("$id")

  log_step "$label"
  _log_write INFO "[$id] início"

  if blocker="$(_module_dep_problem "$id")"; then
    RESULT[$id]=blocked
    REASON[$id]="dependência '$blocker' falhou"
    log_warn "$label: ignorado — dependência '${MOD_LABEL[$blocker]}' falhou."
    _log_write WARN "[$id] bloqueado: ${REASON[$id]}"
    DURATION[$id]=0; return 0
  fi

  if [[ "${FORCE:-0}" != 1 ]] && module_is_installed "$id"; then
    # Sem installed_<id>, "instalado" só quer dizer que o comando existe: valida
    # antes de dar como certo. Não reinstala sozinho, para não trocar pacotes de
    # uma instalação que a pessoa fez de outro jeito.
    rc=0
    if ! declare -F "installed_$fn" >/dev/null && ! is_dry; then
      (
        set -e
        "validate_$fn"
      )
      rc=$?
    fi
    if ((rc == 0)); then
      RESULT[$id]=present
      log_ok "$label já instalado."
      _log_write OK "[$id] já instalado"
    else
      RESULT[$id]=failed
      REASON[$id]="já instalado, mas a validação falhou (reinstale com --force)"
      log_error "$label: ${REASON[$id]}"
      _log_write ERROR "[$id] ${REASON[$id]}"
    fi
    DURATION[$id]=$((SECONDS - start)); return 0
  fi

  # Importante: statement simples (sem `if`/`||`), senão o `set -e` do
  # subshell é desativado pelo bash.
  (
    set -e
    "install_$fn"
  )
  rc=$?

  if ((rc == RC_NOT_APPLICABLE)); then
    RESULT[$id]=skipped
    REASON[$id]="não se aplica a este sistema"
    log_info "$label: não se aplica a este sistema."
  elif ((rc != 0)); then
    RESULT[$id]=failed
    REASON[$id]="install retornou $rc"
    log_error "$label: FALHOU (veja $LOG_FILE)"
  elif is_dry; then
    RESULT[$id]=dryrun
    log_dry "$label seria instalado."
  else
    (
      set -e
      "validate_$fn"
    )
    rc=$?
    if ((rc == 0)); then
      RESULT[$id]=ok
      log_ok "$label instalado e validado."
    else
      RESULT[$id]=failed
      REASON[$id]="validação falhou"
      log_error "$label: instalado, mas a validação falhou."
    fi
  fi

  DURATION[$id]=$((SECONDS - start))
  _log_write INFO "[$id] fim: ${RESULT[$id]} em ${DURATION[$id]}s ${REASON[$id]:+(${REASON[$id]})}"
  return 0 # NUNCA propaga falha de módulo
}

installer_run_all() {
  local id
  for id in "$@"; do installer_run_module "$id"; done
}

# Relatório final. Retorna 1 se algum módulo falhou.
installer_report() {
  local id ok=0 present=0 failed=0 skipped=0 dry=0 icon line total=$((SECONDS - RUN_STARTED))

  printf '\n%s\n%s\n%s\n\n' "======================================" \
    "Resumo da Instalação$(is_dry && echo ' (dry-run — nada foi alterado)')" \
    "======================================"

  for id in "${RUN_ORDER[@]}"; do
    [[ "${MOD_HIDDEN[$id]:-}" == 1 && "${RESULT[$id]}" != failed ]] && continue
    case "${RESULT[$id]}" in
      ok)
        icon="${C_GREEN}✓${C_RESET}"
        ok=$((ok + 1))
        ;;
      present)
        icon="${C_GREEN}✓${C_RESET}"
        present=$((present + 1))
        ;;
      dryrun)
        icon="${C_CYAN}•${C_RESET}"
        dry=$((dry + 1))
        ;;
      skipped)
        icon="${C_YELLOW}–${C_RESET}"
        skipped=$((skipped + 1))
        ;;
      blocked)
        icon="${C_YELLOW}⊘${C_RESET}"
        failed=$((failed + 1))
        ;;
      failed)
        icon="${C_RED}✗${C_RESET}"
        failed=$((failed + 1))
        ;;
    esac
    line="$(printf '%s %-22s' "$icon" "${MOD_LABEL[$id]}")"
    case "${RESULT[$id]}" in
      present) line+=" já instalado" ;;
      dryrun) line+=" seria instalado" ;;
      skipped | blocked | failed) line+=" ${REASON[$id]}" ;;
      ok) line+=" $(fmt_duration "${DURATION[$id]}")" ;;
    esac
    printf '%s\n' "$line"
    _log_write INFO "RESUMO $id=${RESULT[$id]}"
  done

  printf '\n%s instalados · %s já presentes · %s ignorados · %s com falha · tempo total %s\n' \
    "$ok$(is_dry && echo "(+$dry simulados)")" "$present" "$skipped" "$failed" "$(fmt_duration "$total")"

  if [[ -s "$RUN_DIR/notes" ]]; then
    printf '\n%sPróximos passos manuais:%s\n' "$C_BOLD" "$C_RESET"
    sed 's/^/  • /' "$RUN_DIR/notes"
  fi

  printf '\nLog completo:\n  %s\n' "$LOG_FILE"
  _log_write INFO "===== FIM — ok=$ok presentes=$present ignorados=$skipped falhas=$failed tempo=${total}s ====="
  ((failed == 0))
}
