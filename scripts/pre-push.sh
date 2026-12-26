#!/usr/bin/env bash
# Verificações rápidas antes do push, sem instalar nada de verdade.
# Rodar à mão: bash scripts/pre-push.sh
# A instalação real em container roda no CI (ou: tests/run.sh integration).
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
# O hook herda variáveis do Git que confundem os testes que usam git.
# shellcheck disable=SC2046
unset $(git rev-parse --local-env-vars)

STEPS=("ShellCheck|shellcheck" "shfmt|shfmt" "Unit Tests|unit" "Dry-run|dry-run")
log="$(mktemp)"
trap 'rm -f "$log"' EXIT

printf 'ZOREN WORKSTATION — PRE-PUSH CHECKS\n\n'
n=0
for step in "${STEPS[@]}"; do
  name="${step%%|*}" category="${step#*|}"
  n=$((n + 1))
  dots="..............................."
  printf '[%d/%d] %s %s ' "$n" "${#STEPS[@]}" "$name" "${dots:${#name}+10}"
  if bash tests/run.sh "$category" >"$log" 2>&1; then
    echo PASS
  else
    printf 'FAIL\n\n' >&2
    # Mostra o que falhou; sem marcadores conhecidos, o fim da saída.
    if ! grep -E -A6 "^not ok|✗|^In |^diff |falhou|FAIL" "$log" | head -60 >&2; then
      tail -40 "$log" >&2
    fi
    printf '\n✗ pre-push: %s falhou. Push bloqueado.\n' "$name" >&2
    printf '  Para repetir só essa etapa: tests/run.sh %s\n' "$category" >&2
    exit 1
  fi
done

printf '\nAll checks passed!\nPush authorized.\n'
