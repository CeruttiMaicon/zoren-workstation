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
