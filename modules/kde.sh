#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo kde — ajustes do Plasma/Konsole. Só se aplica em sessões KDE;
# em outros desktops retorna 10 ("não se aplica") sem contar como falha.

module_register kde label="KDE: Konsole com Nerd Font" category="Aparência" deps="fonts" \
  desc="Cria o perfil Zoren no Konsole (JetBrainsMono Nerd Font Mono) e o torna padrão"

KONSOLE_PROFILE="$HOME/.local/share/konsole/Zoren.profile"

installed_kde() { [[ -f "$KONSOLE_PROFILE" ]]; }

install_kde() {
  if ! is_kde; then return "$RC_NOT_APPLICABLE"; fi

  write_user_file "$KONSOLE_PROFILE" <<'EOF'
[Appearance]
Font=JetBrainsMono Nerd Font Mono,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1

[General]
Name=Zoren
Parent=FALLBACK/

[Scrolling]
HistorySize=10000
ScrollBarPosition=2
EOF

  local kwrite=""
  command_exists kwriteconfig6 && kwrite=kwriteconfig6
  [[ -z "$kwrite" ]] && command_exists kwriteconfig5 && kwrite=kwriteconfig5
  if [[ -n "$kwrite" ]] || is_dry; then
    run "${kwrite:-kwriteconfig6}" --file konsolerc --group "Desktop Entry" --key DefaultProfile Zoren.profile
  else
    log_warn "kwriteconfig não encontrado: selecione o perfil Zoren manualmente no Konsole."
  fi
}

validate_kde() { [[ -f "$KONSOLE_PROFILE" ]]; }
