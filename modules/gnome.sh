#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo gnome-dock — posição, tamanho e atalhos do dock do Ubuntu.
# Sem installed_: é reaplicado a cada execução. Fora do GNOME não se aplica.

module_register gnome-dock label="GNOME: dock embaixo e atalhos" category="Aparência" deps="base" \
  desc="Dock embaixo, oculto, ícones de 56px e atalhos fixados"

DOCK_SCHEMA="org.gnome.shell.extensions.dash-to-dock"

# Atalhos na ordem do dock. Cada linha: nomes possíveis do mesmo app.
DOCK_APPS=(
  "opendeck"
  "org.gnome.Nautilus"
  "google-chrome com.google.Chrome"
  "dev.warp.Warp"
  "com.microsoft.VSCode code"
  "orca-ide"
  "md.obsidian.Obsidian obsidian"
  "spotify"
  "1password"
)

APP_DIRS="${ZOREN_APP_DIRS:-$HOME/.local/share/applications /usr/share/applications /var/lib/snapd/desktop/applications /var/lib/flatpak/exports/share/applications}"

# Lista GVariant só com os atalhos que existem nesta máquina.
dock_favorites() {
  local names name dir list=""
  for names in "${DOCK_APPS[@]}"; do
    for name in $names; do
      for dir in $APP_DIRS; do
        [[ -e "$dir/$name.desktop" ]] || continue
        list+="${list:+, }'$name.desktop'"
        continue 3
      done
    done
  done
  printf '[%s]' "$list"
}

install_gnome_dock() {
  is_gnome || return "$RC_NOT_APPLICABLE"
  run gsettings set "$DOCK_SCHEMA" dock-position BOTTOM
  run gsettings set "$DOCK_SCHEMA" dock-fixed false
  run gsettings set "$DOCK_SCHEMA" extend-height false
  run gsettings set "$DOCK_SCHEMA" dash-max-icon-size 56
  run gsettings set org.gnome.shell favorite-apps "$(dock_favorites)"
}

validate_gnome_dock() {
  [[ "$(gsettings get "$DOCK_SCHEMA" dock-position)" == "'BOTTOM'" ]]
}
