#!/usr/bin/env bash
# Baixa as ferramentas de teste em versões fixas, conferindo o SHA-256, para
# $ZOREN_TOOLS_DIR (padrão: ~/.cache/zoren-workstation-tests). Não usa sudo.
#   tests/bootstrap.sh            garante bats, shellcheck e shfmt
#   tests/bootstrap.sh bats ...   só as ferramentas pedidas
set -euo pipefail

BATS_VERSION=1.14.0
SHELLCHECK_VERSION=0.12.0
SHFMT_VERSION=3.15.0
TOOLS_DIR="${ZOREN_TOOLS_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/zoren-workstation-tests}"

# fetch <url> <sha256> <destino>
fetch() {
  curl -fsSL --retry 3 -o "$3" "$1"
  echo "$2  $3" | sha256sum -c --quiet - || {
    echo "✗ Hash não confere: $1" >&2
    rm -f "$3"
    return 1
  }
}

case "$(uname -m)" in
  x86_64)
    sc_arch=x86_64 sc_sha=28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754
    fmt_arch=amd64 fmt_sha=f2492d84c0608cccadabf7b1f94f0b669352f17c5d19ecac5f1418b6835f5e41
    ;;
  aarch64)
    sc_arch=aarch64 sc_sha=ce1d8583a588c1065afc6808ee2d80746d463228323281e625300b3c5df35491
    fmt_arch=arm64 fmt_sha=80d76b688845a088c186a33842ab92678de473535e8c4a52a8777d0c69bd435a
    ;;
  *)
    echo "✗ Arquitetura não suportada pelos testes: $(uname -m)" >&2
    exit 1
    ;;
esac

install_bats() {
  local dir="$TOOLS_DIR/bats-$BATS_VERSION"
  [[ -x "$dir/bin/bats" ]] && return 0
  fetch "https://github.com/bats-core/bats-core/archive/refs/tags/v$BATS_VERSION.tar.gz" \
    bb537b70b15b732f6d8827dd6578e3d8ce166636ce1f18ea9a074184fcce9177 "$tmp/bats.tar.gz"
  mkdir -p "$dir"
  tar -xzf "$tmp/bats.tar.gz" -C "$dir" --strip-components=1
}

install_shellcheck() {
  local bin="$TOOLS_DIR/shellcheck-$SHELLCHECK_VERSION"
  [[ -x "$bin" ]] && return 0
  fetch "https://github.com/koalaman/shellcheck/releases/download/v$SHELLCHECK_VERSION/shellcheck-v$SHELLCHECK_VERSION.linux.$sc_arch.tar.xz" \
    "$sc_sha" "$tmp/shellcheck.tar.xz"
  tar -xJf "$tmp/shellcheck.tar.xz" -C "$tmp"
  install -m 755 "$tmp/shellcheck-v$SHELLCHECK_VERSION/shellcheck" "$bin"
}

install_shfmt() {
  local bin="$TOOLS_DIR/shfmt-$SHFMT_VERSION"
  [[ -x "$bin" ]] && return 0
  fetch "https://github.com/mvdan/sh/releases/download/v$SHFMT_VERSION/shfmt_v${SHFMT_VERSION}_linux_$fmt_arch" \
    "$fmt_sha" "$tmp/shfmt"
  install -m 755 "$tmp/shfmt" "$bin"
}

mkdir -p "$TOOLS_DIR"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
(($#)) || set -- bats shellcheck shfmt
for tool in "$@"; do "install_$tool"; done
