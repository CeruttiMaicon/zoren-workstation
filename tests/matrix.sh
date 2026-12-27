#!/usr/bin/env bash
# Nível 1 da matriz de compatibilidade: instalação real em containers.
#   tests/matrix.sh                       todas as distribuições
#   tests/matrix.sh debian ubuntu-lts     só essas
# As imagens têm nomes que andam sozinhos para a versão nova.
# Kubuntu, Zorin OS e Pop!_OS não têm imagem oficial: não são testados aqui.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=tests/report.sh
source "$ROOT/tests/report.sh"

declare -A IMAGES=(["ubuntu-lts"]=ubuntu:latest ["ubuntu"]=ubuntu:rolling ["debian"]=debian:stable)
(($#)) || set -- ubuntu-lts ubuntu debian
OUT="${ZOREN_REPORT_DIR:-$ROOT/docs/compat}"
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
failed=()

for id in "$@"; do
  image="${IMAGES[$id]:-}"
  [[ -n "$image" ]] || {
    echo "Distribuição desconhecida: $id (use: ${!IMAGES[*]})" >&2
    exit 2
  }
  docker pull -q "$image" >/dev/null || exit 1
  # shellcheck disable=SC2016
  info="$(docker run --rm "$image" sh -c '. /etc/os-release; echo "$NAME|$VERSION_ID|$(dpkg --print-architecture)"')" || exit 1
  IFS='|' read -r name version arch <<<"$info"
  name="${name% GNU/Linux}"
  row=("$name" "$version" "$arch" container)
  printf '\n================ %s %s (%s) ================\n' "$name" "$version" "$image"
  report_start "$OUT/$id-container.tsv"

  rc=0
  ZOREN_TEST_IMAGE="$image" bash "$ROOT/tests/functional.sh" 2>&1 | tee "$LOG" || rc=1
  report_summary "$LOG" "${row[@]}"
  # Falha que não é de um módulo (repetir a instalação, shell, rede).
  if ((rc)); then
    report_row "${row[@]}" "instalação de terminal" falhou "$(tail -3 "$LOG")"
    failed+=("$id:terminal")
  fi

  for suite in php node docker recovery; do
    case $suite in
      php) modules="php composer" ;;
      node) modules="nvm node pnpm" ;;
      docker) modules="docker" ;;
      recovery) modules="recuperação de falhas" ;;
    esac
    result=passou error=""
    if ! ZOREN_TEST_BASE="$image" bash "$ROOT/tests/docker/run-tests.sh" "$suite" 2>&1 | tee "$LOG"; then
      result=falhou error="$(grep -m3 '^not ok' "$LOG")"
      failed+=("$id:$suite")
    fi
    if [[ $suite == recovery ]]; then
      report_row "${row[@]}" "$modules" "$result" "$error"
    else
      for module in $modules; do report_row "${row[@]}" "$module" "$result" "$error"; done
    fi
  done
done

bash "$ROOT/scripts/gen-compat-doc.sh"
((${#failed[@]} == 0)) || {
  echo "Falhou: ${failed[*]}" >&2
  exit 1
}
echo "Matriz de containers: tudo passou."
