#!/usr/bin/env bats
# O hook de verdade, em um repositório descartável, com um orquestrador de
# mentira que falha na categoria indicada pelo arquivo "quebrar".

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  REPO="$BATS_TEST_TMPDIR/repo"
  export HOME="$BATS_TEST_TMPDIR/home" GIT_CONFIG_NOSYSTEM=1
  mkdir -p "$HOME" "$REPO/scripts" "$REPO/tests"
  cp -r "$ROOT/.githooks" "$REPO/"
  cp "$ROOT/scripts/pre-push.sh" "$ROOT/scripts/setup-hooks.sh" "$REPO/scripts/"
  printf 'cd "$(dirname "$0")/.."\nif [ "$1" = "$(cat quebrar 2>/dev/null)" ]; then echo "not ok 1 $1"; exit 1; fi\n' >"$REPO/tests/run.sh"
  git init -q --bare "$BATS_TEST_TMPDIR/remoto.git"
  cd "$REPO" || return 1
  git init -q -b main
  git config user.email t@example.invalid
  git config user.name t
  git config commit.gpgsign false
  git remote add origin "$BATS_TEST_TMPDIR/remoto.git"
  bash scripts/setup-hooks.sh >/dev/null
  git add -A
  git commit -qm inicial
}

remoto() { git --git-dir="$BATS_TEST_TMPDIR/remoto.git" rev-parse --verify -q main; }

@test "push passa quando as quatro etapas passam" {
  run git push origin main
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *"[4/4] Dry-run"*PASS*"Push authorized."* ]]
  remoto
}

@test "cada etapa que falha bloqueia o push e é identificada" {
  local par
  for par in shellcheck:ShellCheck shfmt:shfmt "unit:Unit Tests" dry-run:Dry-run; do
    echo "${par%%:*}" >quebrar
    run git push origin main
    echo "$output"
    [ "$status" -ne 0 ]
    [[ "$output" == *"${par#*:} falhou. Push bloqueado."* ]]
    [[ "$output" == *"not ok 1 ${par%%:*}"* ]]
    ! remoto
  done
}

@test "setup-hooks --remove desliga o hook" {
  echo unit >quebrar
  bash scripts/setup-hooks.sh --remove
  git push -q origin main
  remoto
}
