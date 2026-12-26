# shellcheck disable=SC2034  # variáveis lidas pelos testes e pelas libs
# Carrega as libs e os módulos reais em um HOME descartável.
ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
FIXTURES="$ROOT/tests/fixtures"

# lib/helpers.sh também tem um `run`: o do Bats passa a se chamar bats_run.
eval "$(declare -f run | sed '1s/^run /bats_run /')"

# Como no install.sh, o motor roda sem `set -e` (cada módulo liga o seu).
engine() {
  local rc=0
  set +eET
  "$@"
  rc=$?
  set -eET
  return "$rc"
}

load_zoren() {
  export HOME="$BATS_TEST_TMPDIR/home" NO_COLOR=1
  mkdir -p "$HOME"
  export ZOREN_ROOT="$ROOT" RUN_DIR="$BATS_TEST_TMPDIR/run" LOG_FILE="$BATS_TEST_TMPDIR/log"
  mkdir -p "$RUN_DIR"
  ZOREN_VERSION=test DRY_RUN=0 FORCE=0 VERBOSE=0 NO_UI=1 ASSUME_YES=1 RUN_STARTED=0
  local lib
  for lib in logger helpers system ui registry installer; do
    # shellcheck disable=SC1090
    source "$ROOT/lib/$lib.sh"
  done
}

# Módulo de mentira: fake <id> [deps] [comando do install] [comando do validate]
# Registra cada instalação em $CALLS.
fake() {
  local id=$1 fn=${1//-/_}
  CALLS="$BATS_TEST_TMPDIR/calls"
  module_register "$id" label="$id" deps="${2:-}"
  eval "install_$fn() { echo $id >>\"\$CALLS\"; ${3:-true}; }"
  eval "validate_$fn() { ${4:-true}; }"
}
