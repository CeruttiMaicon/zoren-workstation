#!/usr/bin/env bats
load helper

in_shell() { bash -ic "$1" 2>/dev/null; }

@test "instala nvm, Node e pnpm" {
  run zoren --modules node,pnpm
  echo "$output" | tail -30
  [ "$status" -eq 0 ]
}

@test "Node é a versão configurada no módulo" {
  local expected
  expected="$(sed -n 's/^NODE_VERSION="${ZOREN_NODE_VERSION:-\(.*\)}"$/\1/p' "$HOME/zw/modules/node.sh")"
  [ -n "$expected" ]
  [ "$(in_shell 'node --version')" = "v$expected" ]
}

@test "pnpm funciona em um terminal novo" {
  [ -n "$(in_shell 'pnpm --version')" ]
}

@test "reinstalar não muda o sistema" {
  assert_idempotent node,pnpm
}
