#!/usr/bin/env bash
# shellcheck shell=bash
# Relatório de compatibilidade: um arquivo TSV por distribuição e nível em
# docs/compat/. Usado por tests/matrix.sh e tests/vm/run-vm.sh.

# Módulos que não dependem de tela. Logins, dock e atalhos ficam de fora.
# shellcheck disable=SC2034  # usada por quem carrega este arquivo
HEADLESS_MODULES="update,git,docker,zsh,starship,eza,btop,nvm,node,pnpm,bun,php,composer,chrome,spotify,1password,warp,insomnia,obsidian,discord,vscode,cursor,flameshot,inkscape,obs,vlc,tailscale,claude,kiro,orca,opendeck,openlogi,openrgb,steam,ollama,fonts,firacode"

REPORT_HEADER=$'distro\tversao\tarquitetura\tnivel\tmodulo\tresultado\tdata\tprojeto\terro'

# report_start <arquivo>
report_start() {
  REPORT_FILE=$1
  mkdir -p "$(dirname "$REPORT_FILE")"
  printf '%s\n' "$REPORT_HEADER" >"$REPORT_FILE"
}

# report_row <distro> <versão> <arq> <nível> <módulo> <passou|falhou> [erro]
report_row() {
  local root version
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  version="$(sed -n 's/^ZOREN_VERSION="\(.*\)"$/\1/p' "$root/install.sh")"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$5" "$6" \
    "$(date -u +%Y-%m-%d)" "$version" "$(tr '\t\n' '  ' <<<"${7:-}" | sed 's/ *$//')" >>"$REPORT_FILE"
}

# report_summary <log> <distro> <versão> <arq> <nível>
# Converte as linhas "RESUMO id=status" do instalador em linhas do relatório.
report_summary() {
  local log=$1 id status
  shift
  while IFS='=' read -r id status; do
    case $status in
      ok | present) report_row "$@" "$id" passou ;;
      skipped) ;;
      *) report_row "$@" "$id" falhou "$status" ;;
    esac
  done < <(sed -n 's/.*RESUMO \([^ =]*=[^ ]*\).*/\1/p' "$log" | awk -F= '{ last[$1] = $2 } END { for (i in last) print i "=" last[i] }' | sort)
}
