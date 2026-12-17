#!/usr/bin/env bash
# shellcheck shell=bash
# lib/logger.sh — log centralizado (arquivo) + mensagens coloridas no console.
#
# Tudo que aparece no console também vai para o arquivo de log, com timestamp
# e nível. A saída dos comandos executados via `run` vai só para o log
# (ou para o console também, com --verbose).

LOG_FILE="${LOG_FILE:-$HOME/.zoren-workstation/logs/install.log}"

# Cores só quando stdout é um terminal e NO_COLOR não está definido.
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'; C_DIM=$'\033[2m'
  C_RED=$'\033[31m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'
  C_BLUE=$'\033[34m'; C_CYAN=$'\033[36m'
else
  C_RESET=''; C_BOLD=''; C_DIM=''; C_RED=''; C_GREEN=''; C_YELLOW=''; C_BLUE=''; C_CYAN=''
fi

_log_write() {
  printf '%s [%-5s] %s\n' "$(date '+%F %T')" "$1" "$2" >>"$LOG_FILE" 2>/dev/null || true
}

log_init() {
  if ! mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || ! touch "$LOG_FILE" 2>/dev/null; then
    LOG_FILE="/tmp/zoren-workstation.log"
    touch "$LOG_FILE"
  fi
  _log_write INFO "===== Zoren Workstation v${ZOREN_VERSION:-?} — INÍCIO (dry-run=${DRY_RUN:-0}) ====="
}

log_info()  { printf '%s\n' "${C_BLUE}ℹ${C_RESET} $*";            _log_write INFO  "$*"; }
log_ok()    { printf '%s\n' "${C_GREEN}✓${C_RESET} $*";           _log_write OK    "$*"; }
log_warn()  { printf '%s\n' "${C_YELLOW}!${C_RESET} $*" >&2;      _log_write WARN  "$*"; }
log_error() { printf '%s\n' "${C_RED}✗${C_RESET} $*" >&2;         _log_write ERROR "$*"; }
log_step()  { printf '\n%s\n' "${C_BOLD}${C_CYAN}▶ $*${C_RESET}"; _log_write STEP  "$*"; }
log_dry()   { printf '%s\n' "  ${C_DIM}[dry-run]${C_RESET} $*";   _log_write DRY   "$*"; }
log_cmd()   { printf '%s\n' "  ${C_DIM}\$ $*${C_RESET}";          _log_write CMD   "$*"; }

# Mensagem fatal (só para erros que impedem o início — nunca dentro de módulos).
die() { log_error "$*"; exit 1; }

# "1h 02m 03s" a partir de segundos.
fmt_duration() {
  local s=$1
  if   (( s >= 3600 )); then printf '%dh %02dm %02ds' $((s/3600)) $((s%3600/60)) $((s%60))
  elif (( s >= 60 ));   then printf '%dm %02ds' $((s/60)) $((s%60))
  else                       printf '%ds' "$s"
  fi
}
