#!/usr/bin/env bash
# Verificações antes do push: lint, testes, simulação dos perfis e uma
# instalação de verdade em um container limpo.
#   ZOREN_SKIP_FUNCTIONAL=1 git push   # pula só a instalação no container
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
# O hook herda variáveis do Git que confundem os testes que usam git.
# shellcheck disable=SC2046
unset $(git rev-parse --local-env-vars)

fail() {
  echo "✗ pre-push: $*" >&2; exit 1
}
FILES=(install.sh lib/*.sh modules/*.sh tests/*.sh scripts/*.sh)

echo "▶ ShellCheck"
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -x -S warning "${FILES[@]}" || fail "ShellCheck"
elif docker info >/dev/null 2>&1; then
  docker run --rm -v "$PWD:/mnt:ro" -w /mnt koalaman/shellcheck:stable -x -S warning "${FILES[@]}" ||
    fail "ShellCheck"
else
  fail "instale o shellcheck (ou o Docker)"
fi

echo "▶ Testes"
bash tests/run.sh >/tmp/zoren-pre-push.log 2>&1 || {
  grep -E "✗|falhas" /tmp/zoren-pre-push.log
  fail "testes"
}

echo "▶ Simulação de todos os perfis"
home="$(mktemp -d)"
trap 'rm -rf "$home"' EXIT
for profile in profiles/*.conf; do
  name="$(basename "$profile" .conf)"
  HOME="$home" bash install.sh --dry-run --profile "$name" >/tmp/zoren-pre-push.log 2>&1 ||
    {
      tail -20 /tmp/zoren-pre-push.log
      fail "perfil $name"
    }
done

if [[ "${ZOREN_SKIP_FUNCTIONAL:-0}" == 1 ]]; then
  echo "▶ Instalação no container: pulada"
else
  echo "▶ Instalação no container (alguns minutos)"
  bash tests/functional.sh || fail "instalação no container"
fi
echo "✓ pre-push ok"
