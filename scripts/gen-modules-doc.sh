#!/usr/bin/env bash
# Gera docs/modules/index.md a partir do registro de módulos (fonte única da verdade).
# Executado por `npm run docs:prepare`.
# shellcheck disable=SC2034,SC1090  # variáveis lidas pelas libs; source dinâmico
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ZOREN_ROOT="$ROOT"; RUN_DIR="$(mktemp -d)"; LOG_FILE=/dev/null; DRY_RUN=1; ZOREN_VERSION=doc
for f in logger helpers system ui registry installer; do source "$ROOT/lib/$f.sh"; done
modules_load; profiles_load

out="$ROOT/docs/modules/index.md"
{
  echo '# Catálogo de módulos'
  echo
  echo '<!-- GERADO por scripts/gen-modules-doc.sh — não edite à mão. -->'
  echo
  echo 'Use o **ID** em `--modules`. A coluna *Requer* mostra dependências que entram automaticamente.'
  echo
  echo '| ID | Módulo | Categoria | Requer | Descrição |'
  echo '|---|---|---|---|---|'
  for id in $(modules_sorted); do
    deps="${MOD_DEPS[$id]// /, }"
    printf '| `%s` | %s | %s | %s | %s |\n' "$id" "${MOD_LABEL[$id]}" "${MOD_CATEGORY[$id]}" "${deps:+\`${deps//, /\`, \`}\`}" "${MOD_DESC[$id]:-}"
  done
  echo
  echo '::: info Módulo `base`'
  echo 'Instalado automaticamente antes de todos os outros: curl, wget, gnupg, unzip, zip, jq, build-essential e afins.'
  echo ':::'
} >"$out"
rm -rf "$RUN_DIR"
echo "gerado: $out"
