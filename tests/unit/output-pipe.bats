#!/usr/bin/env bats

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  export HOME="$BATS_TEST_TMPDIR/home" NO_COLOR=1
  mkdir -p "$HOME" "$BATS_TEST_TMPDIR/bin"
  # sudo e dpkg-query falsos: a instalação "de verdade" não toca no sistema.
  printf '#!/bin/sh\nexit 0\n' >"$BATS_TEST_TMPDIR/bin/sudo"
  printf '#!/bin/sh\necho "install ok installed"\n' >"$BATS_TEST_TMPDIR/bin/dpkg-query"
  chmod +x "$BATS_TEST_TMPDIR"/bin/*
}

# O processo que mantém o sudo ativo não pode segurar a saída depois do fim.
@test "quem captura a saída não fica esperando o keepalive do sudo" {
  local start=$SECONDS out
  out="$(PATH="$BATS_TEST_TMPDIR/bin:$PATH" bash "$ROOT/install.sh" -y --modules git 2>&1)"
  echo "$out"
  [[ "$out" == *"Resumo da Instalação"* ]]
  ((SECONDS - start < 20))
}
