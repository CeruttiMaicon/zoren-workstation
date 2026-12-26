#!/usr/bin/env bash
# Liga (ou desliga, com --remove) os Git Hooks versionados em .githooks/.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
case "${1:-}" in
  "")
    git config core.hooksPath .githooks
    echo "Hooks ligados: o pre-push roda antes de cada push."
    ;;
  --remove)
    git config --unset core.hooksPath || true
    echo "Hooks desligados."
    ;;
  *)
    echo "Uso: scripts/setup-hooks.sh [--remove]" >&2
    exit 2
    ;;
esac
