#!/usr/bin/env bash
# Testes do Zoren Workstation (sem dependências externas). Uso: tests/run.sh
# Tudo roda com HOME temporário e --dry-run: nenhum teste altera a máquina.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export NO_COLOR=1
PASS=0; FAIL=0

ok()   { PASS=$((PASS + 1)); printf '  ✓ %s\n' "$1"; }
bad()  { FAIL=$((FAIL + 1)); printf '  ✗ %s\n' "$1"; }
check() { # check "descrição" comando...
  local desc=$1; shift
  if "$@" >/dev/null 2>&1; then ok "$desc"; else bad "$desc"; fi
}
zoren() { HOME="$TMP_HOME" "$ROOT/install.sh" "$@" 2>&1; }

TMP_HOME="$(mktemp -d)"; trap 'rm -rf "$TMP_HOME"' EXIT

echo "Sintaxe"
for f in "$ROOT"/install.sh "$ROOT"/lib/*.sh "$ROOT"/modules/*.sh "$ROOT"/tests/*.sh; do
  check "bash -n ${f#"$ROOT"/}" bash -n "$f"
done

echo "ShellCheck"
if command -v shellcheck >/dev/null; then
  check "shellcheck" shellcheck -x -S warning "$ROOT"/install.sh "$ROOT"/lib/*.sh "$ROOT"/modules/*.sh
else
  echo "  (shellcheck não instalado — pulado)"
fi

echo "Contrato dos módulos (install_/validate_ para cada módulo registrado)"
out="$(HOME="$TMP_HOME" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); DRY_RUN=1; LOG_FILE=/dev/null; ZOREN_VERSION=test
  for f in logger helpers system ui registry installer; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load
  for id in "${MODULE_IDS[@]}"; do
    fn=$(module_fn "$id")
    declare -F "install_$fn"  >/dev/null || echo "FALTA install_$fn"
    declare -F "validate_$fn" >/dev/null || echo "FALTA validate_$fn"
    for d in ${MOD_DEPS[$id]}; do module_exists "$d" || echo "DEP INEXISTENTE $id -> $d"; done
  done
  # dependências sem ciclo
  resolve_order "${MODULE_IDS[@]}" >/dev/null || echo "CICLO/ERRO em resolve_order"
' 2>&1)"
if [[ -z "$out" ]]; then ok "todos os módulos cumprem o contrato"; else bad "contrato:"; echo "$out" | sed 's/^/      /'; fi

echo "Perfis referenciam módulos existentes"
bad_profiles="$(HOME="$TMP_HOME" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load; profiles_load
  for p in "${PROFILE_IDS[@]}"; do for m in ${PROFILE_MODULES[$p]}; do module_exists "$m" || echo "$p -> $m"; done; done
' 2>&1)"
if [[ -z "$bad_profiles" ]]; then ok "perfis válidos"; else bad "perfis: $bad_profiles"; fi

echo "CLI"
check "--help"           zoren --help
check "--version"        zoren --version
check "--list"           zoren --list
out="$(zoren --dry-run --profile laravel)"; rc=$?
[[ $rc -eq 0 ]] && ok "dry-run laravel termina com 0" || bad "dry-run laravel saiu com $rc"
grep -q "Resumo da Instalação" <<<"$out" && ok "relatório final impresso" || bad "sem relatório"
grep -q "Composer" <<<"$out" && ok "Composer incluído" || bad "Composer ausente"
out="$(zoren --dry-run --modules composer)"
grep -q "PHP" <<<"$out" && ok "dependência: composer puxa PHP" || bad "composer não puxou php"
out="$(zoren --dry-run --profile laravel --exclude docker,bun)"
grep -q "▶ Docker" <<<"$out" && bad "--exclude não removeu docker" || ok "--exclude remove módulos"
zoren --modules inexistente --dry-run >/dev/null; [[ $? -ne 0 ]] && ok "módulo inexistente falha" || bad "módulo inexistente passou"
[[ ! -e "$TMP_HOME/.bashrc" ]] && ok "dry-run não criou arquivos no HOME (rc)" || bad "dry-run alterou o HOME"

echo "Isolamento de falhas"
out="$(HOME="$TMP_HOME" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); DRY_RUN=0; FORCE=0; LOG_FILE="$HOME/t.log"; ZOREN_VERSION=test; RUN_STARTED=$SECONDS
  for f in logger helpers system ui registry installer; do source "$ZOREN_ROOT/lib/$f.sh"; done
  module_register a label=A deps=""; module_register b label=B deps="a"; module_register c label=C deps=""
  install_a() { false; echo nao-deve-chegar-aqui; }; validate_a() { true; }
  install_b() { true; }; validate_b() { true; }
  install_c() { true; }; validate_c() { true; }
  log_init; installer_run_all a b c; installer_report
' 2>&1)"
grep -q "✗ A" <<<"$out" && ok "módulo A falhou" || bad "A deveria falhar"
grep -q "⊘ B" <<<"$out" && ok "B bloqueado pela dependência" || bad "B deveria ser bloqueado"
grep -q "✓ C" <<<"$out" && ok "C instalou apesar da falha de A" || bad "C deveria instalar"
grep -q "nao-deve-chegar-aqui" <<<"$out" && bad "set -e do módulo não funcionou" || ok "set -e interrompe só o módulo"

printf '\n%d ok, %d falhas\n' "$PASS" "$FAIL"
((FAIL == 0))
