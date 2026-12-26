#!/usr/bin/env bats
load helper

setup() { load_zoren; }

@test "primeiro comando que falha interrompe o módulo" {
  fake a "" 'false; echo depois >>"$CALLS"'
  engine installer_run_module a
  [ "${RESULT[a]}" = failed ]
  [ "$(cat "$CALLS")" = a ]
}

@test "comando inexistente falha o módulo" {
  fake a "" 'run comando-que-nao-existe'
  engine installer_run_module a
  [ "${RESULT[a]}" = failed ]
}

@test "permissão negada falha o módulo" {
  printf 'x' >"$BATS_TEST_TMPDIR/sem-exec"
  fake a "" "run '$BATS_TEST_TMPDIR/sem-exec'"
  engine installer_run_module a
  [ "${RESULT[a]}" = failed ]
}

@test "download indisponível falha depois das tentativas" {
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/bin/sh\necho x >>"%s/curl"\nexit 22\n' "$BATS_TEST_TMPDIR" >"$BATS_TEST_TMPDIR/bin/curl"
  printf '#!/bin/sh\nexit 0\n' >"$BATS_TEST_TMPDIR/bin/sleep"
  chmod +x "$BATS_TEST_TMPDIR"/bin/*
  PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  bats_run download https://exemplo.invalido/x "$BATS_TEST_TMPDIR/x"
  [ "$status" -ne 0 ]
  [ "$(wc -l <"$BATS_TEST_TMPDIR/curl")" -eq 3 ]
}

@test "módulo independente continua e o relatório acusa a falha" {
  fake a "" false
  fake c
  engine installer_run_all a c
  [ "${RESULT[c]}" = ok ]
  bats_run installer_report
  [ "$status" -ne 0 ]
  [[ "$output" == *"✗ a"* && "$output" == *"✓ c"* ]]
}

@test "corrigida a causa, a nova tentativa instala" {
  fake a "" '[[ -e "$BATS_TEST_TMPDIR/consertado" ]]'
  engine installer_run_module a
  [ "${RESULT[a]}" = failed ]
  : >"$BATS_TEST_TMPDIR/consertado"
  engine installer_run_module a
  [ "${RESULT[a]}" = ok ]
}

@test "Ctrl+C no meio interrompe a instalação inteira" {
  # O terminal manda o sinal para o grupo todo: setsid isola o grupo do teste.
  bats_run setsid -w bash -c '
    set -uo pipefail
    export HOME="$1/home" RUN_DIR="$1" LOG_FILE="$1/log" ZOREN_VERSION=test DRY_RUN=0 RUN_STARTED=0
    for f in logger helpers system ui registry installer; do source "$2/lib/$f.sh"; done
    module_register a label=A
    module_register b label=B
    install_a() { kill -INT 0; sleep 2; }
    install_b() { : >"$RUN_DIR/b-rodou"; }
    validate_a() { true; }
    validate_b() { true; }
    installer_run_all a b
  ' _ "$BATS_TEST_TMPDIR" "$ROOT"
  [ "$status" -ne 0 ]
  [ ! -e "$BATS_TEST_TMPDIR/b-rodou" ]
}
