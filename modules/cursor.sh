#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos cursor, kiro e claude.

# --- cursor (IDE) ----------------------------------------------------------
# O link de download do .deb é o endpoint de updates da Cursor; se ele mudar,
# aponte para o novo com ZOREN_CURSOR_DEB_URL.
module_register cursor label="Cursor" category="Editores" deps="base" cmd="cursor" \
  desc="Editor com IA (.deb oficial)"

CURSOR_DEB_URL="${ZOREN_CURSOR_DEB_URL:-https://api2.cursor.sh/updates/download/golden/linux-x64-deb/cursor/latest}"

install_cursor() {
  require_arch amd64 || return 1
  install_deb_from_url "$CURSOR_DEB_URL" cursor.deb
}

validate_cursor() { command_exists cursor; }

# --- kiro (CLI) ------------------------------------------------------------
module_register kiro label="Kiro CLI" category="Editores" deps="base" cmd="kiro-cli" \
  desc="Kiro CLI (instalador oficial)"

install_kiro()  { run_sh "curl -fsSL https://cli.kiro.dev/install | bash"; }
validate_kiro() { bin_exists kiro-cli; }

# --- claude (Claude Code) --------------------------------------------------
module_register claude label="Claude Code" category="Editores" deps="base" cmd="claude" \
  desc="Claude Code CLI (instalador oficial)"

install_claude()  { run_sh "curl -fsSL https://claude.ai/install.sh | bash"; }
validate_claude() { bin_exists claude; }

# --- orca (IDE, Stably) ----------------------------------------------------
# Sempre a release mais recente do GitHub. O pacote é `orca-ide` (o `orca` do
# apt é o leitor de telas). "Instalado" só vale se a versão for a mais recente,
# então rodar de novo atualiza.
module_register orca label="Orca IDE" category="Editores" deps="base" \
  desc="Orca IDE (stablyai/orca) — sempre a última release (.deb)"

ORCA_REPO="stablyai/orca"

installed_orca() {
  local current latest
  current="$(dpkg-query -W -f='${Version}' orca-ide 2>/dev/null)" || return 1
  latest="$(github_latest_version "$ORCA_REPO")"
  # Sem rede/API: considera instalado em vez de reinstalar às cegas.
  [[ -z "$latest" || "$current" == "$latest" ]]
}

install_orca() {
  local url="" version
  version="$(github_latest_version "$ORCA_REPO")"
  [[ -n "$version" ]] &&
    url="https://github.com/${ORCA_REPO}/releases/download/v${version}/orca-ide_${version}_${ARCH}.deb"
  if [[ -z "$url" ]]; then
    is_dry && url="https://github.com/${ORCA_REPO}/releases/latest (orca-ide_<versão>_${ARCH}.deb)" || {
      log_error "Não achei o .deb do Orca para $ARCH na última release de $ORCA_REPO."
      return 1
    }
  fi
  install_deb_from_url "$url" orca.deb
}

validate_orca() { pkg_is_installed orca-ide; }
