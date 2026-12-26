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

echo "▶ Qualidade (sintaxe, ShellCheck, shfmt)"
bash tests/run.sh quality >/tmp/zoren-pre-push.log 2>&1 || {
  tail -40 /tmp/zoren-pre-push.log
  fail "qualidade"
}

echo "▶ Testes"
bash tests/run.sh unit >/tmp/zoren-pre-push.log 2>&1 ||
  {
    grep -E "✗|falhas|^not ok|^#|FAIL" /tmp/zoren-pre-push.log | head -60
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
