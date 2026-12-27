#!/usr/bin/env bash
# Orquestrador dos testes. Uso: tests/run.sh [categoria]
#   quality (= shellcheck + shfmt) · shellcheck · shfmt · unit · dry-run
#   integration · compatibility · all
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
  printf '%s\n' install.sh lib/*.sh modules/*.sh profiles/*.conf scripts/*.sh tests/*.sh tests/unit/*.sh tests/unit/*.bash \
    tests/docker/*.sh tests/vm/*.sh tests/iso/*.sh tests/integration/*.bash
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
  "$TOOLS_DIR/shfmt-$SHFMT_VERSION" -d "${files[@]}" tests/unit/*.bats tests/integration/*.bats
}

check_shellcheck() {
  bash tests/bootstrap.sh shellcheck || return 1
  step "Sintaxe" syntax
  step "ShellCheck" lint
}

check_shfmt() {
  bash tests/bootstrap.sh shfmt || return 1
  step "shfmt" format
}

quality() {
  check_shellcheck
  check_shfmt
}

# Simulação completa de cada perfil, em um HOME descartável.
profiles_dry_run() {
  local home profile name rc=0 out
  home="$(mktemp -d)"
  for profile in profiles/*.conf; do
    name="$(basename "$profile" .conf)"
    if out="$(HOME="$home" bash install.sh --dry-run -y --profile "$name" 2>&1)"; then
      echo "  ok $name"
    else
      echo "  perfil $name falhou:"
      tail -20 <<<"$out"
      rc=1
    fi
  done
  rm -rf "$home"
  return "$rc"
}

dry_run() {
  step "Dry-run dos perfis" profiles_dry_run
}

unit() {
  bash tests/bootstrap.sh bats || return 1
  step "Testes Bats" "$TOOLS_DIR/bats-$BATS_VERSION/bin/bats" tests/unit
  step "Regressões" bash tests/unit/regressions.sh
}

integration() {
  step "Instalação em container" bash tests/functional.sh
  step "Módulos prioritários (PHP, Composer, Node, Docker)" bash tests/docker/run-tests.sh
}

# Matriz de distribuições em containers. Fica fora do "all" por repetir a
# integração em cada distribuição.
compatibility() {
  step "Matriz de distribuições (containers)" bash tests/matrix.sh
}

case "${1:-unit}" in
  quality) quality || FAILED+=(quality) ;;
  shellcheck) check_shellcheck || FAILED+=(shellcheck) ;;
  shfmt) check_shfmt || FAILED+=(shfmt) ;;
  dry-run) dry_run ;;
  unit) unit || FAILED+=(unit) ;;
  integration) integration ;;
  compatibility) compatibility ;;
  all)
    quality
    unit
    dry_run
    integration
    printf '\ncompatibility: NÃO EXECUTADO aqui (rode: tests/run.sh compatibility)\n'
    ;;
  *)
    echo "Uso: tests/run.sh [quality|shellcheck|shfmt|unit|dry-run|integration|compatibility|all]" >&2
    exit 2
    ;;
esac

printf '\n'
if ((${#FAILED[@]})); then
  echo "Falhou: ${FAILED[*]}" >&2
  exit 1
fi
echo "Tudo o que foi executado passou."
