#!/usr/bin/env bash
# Orquestrador dos testes. Uso: tests/run.sh [quality|unit|integration|compatibility|all]
# Sem argumento roda `unit`. As ferramentas vêm de tests/bootstrap.sh.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1
export NO_COLOR=1
TOOLS_DIR="${ZOREN_TOOLS_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/zoren-workstation-tests}"
BATS_VERSION="$(sed -n 's/^BATS_VERSION=//p' tests/bootstrap.sh)"
SHELLCHECK_VERSION="$(sed -n 's/^SHELLCHECK_VERSION=//p' tests/bootstrap.sh)"
SHFMT_VERSION="$(sed -n 's/^SHFMT_VERSION=//p' tests/bootstrap.sh)"

FAILED=()
# step <nome> <comando...>
step() {
  local name=$1
  shift
  printf '\n▶ %s\n' "$name"
  if "$@"; then
    printf '  PASS %s\n' "$name"
  else
    printf '  FAIL %s\n' "$name" >&2
    FAILED+=("$name")
    return 1
  fi
}

scripts() {
  printf '%s\n' install.sh lib/*.sh modules/*.sh profiles/*.conf scripts/*.sh tests/*.sh tests/unit/*.sh tests/unit/*.bash
}

syntax() {
  local f rc=0
  while IFS= read -r f; do bash -n "$f" || rc=1; done < <(scripts)
  return "$rc"
}

lint() {
  local files
  mapfile -t files < <(scripts | grep -v '^profiles/')
  "$TOOLS_DIR/shellcheck-$SHELLCHECK_VERSION" -S warning "${files[@]}"
}

# Só confere (-d): nunca altera arquivos. As regras estão no .editorconfig.
format() {
  local files
  mapfile -t files < <(scripts | grep -v '^profiles/')
  "$TOOLS_DIR/shfmt-$SHFMT_VERSION" -d "${files[@]}"
}

quality() {
  bash tests/bootstrap.sh shellcheck shfmt || return 1
  step "Sintaxe" syntax
  step "ShellCheck" lint
  step "shfmt" format
}

unit() {
  bash tests/bootstrap.sh bats || return 1
  step "Testes Bats" "$TOOLS_DIR/bats-$BATS_VERSION/bin/bats" tests/unit
  step "Regressões" bash tests/unit/regressions.sh
}

integration() {
  step "Instalação em container" bash tests/functional.sh
}

# Ainda não há testes: nunca pode aparecer como aprovado.
compatibility() {
  echo
  echo "compatibility: NÃO EXECUTADO (a matriz de distribuições ainda não foi implementada)" >&2
  return 2
}

case "${1:-unit}" in
  quality) quality || FAILED+=(quality) ;;
  unit) unit || FAILED+=(unit) ;;
  integration) integration ;;
  compatibility)
    compatibility
    exit 2
    ;;
  all)
    quality
    unit
    integration
    compatibility
    ;;
  *)
    echo "Uso: tests/run.sh [quality|unit|integration|compatibility|all]" >&2
    exit 2
    ;;
esac

printf '\n'
if ((${#FAILED[@]})); then
  echo "Falhou: ${FAILED[*]}" >&2
  exit 1
fi
echo "Tudo o que foi executado passou."
