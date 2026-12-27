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
  "com.onepassword.OnePassword 1password"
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

# --- gnome-clock -----------------------------------------------------------
module_register gnome-clock label="GNOME: relógio completo" category="Aparência" deps="base" \
  desc="Dia da semana, data e segundos na barra superior"

CLOCK_SCHEMA="org.gnome.desktop.interface"

install_gnome_clock() {
  is_gnome || return "$RC_NOT_APPLICABLE"
  local key
  for key in clock-show-weekday clock-show-date clock-show-seconds; do
    run gsettings set "$CLOCK_SCHEMA" "$key" true
  done
}

validate_gnome_clock() { [[ "$(gsettings get "$CLOCK_SCHEMA" clock-show-seconds)" == true ]]; }

# --- flameshot-gui ---------------------------------------------------------
# Usado pelo atalho de teclado e pelo menu de ações do OpenLogi.
FLAMESHOT_GUI="$HOME/.local/bin/flameshot-gui"

write_flameshot_gui() {
  write_user_file "$FLAMESHOT_GUI" <<'EOF'
#!/bin/sh
# Roda como serviço do usuário porque, dentro do escopo "app-gnome-*" criado
# pelo GNOME, o portal nega a captura de tela.
exec systemd-run --user --quiet --collect --unit="flameshot-capture-$$" \
  /usr/bin/flameshot gui "$@"
EOF
  run chmod +x "$FLAMESHOT_GUI"
}

# --- gnome-shortcuts -------------------------------------------------------
module_register gnome-shortcuts label="GNOME: atalhos de teclado" category="Aparência" deps="base" \
  desc="Atalhos do Flameshot, OpenDeck e Warp Terminal"

MEDIA_SCHEMA="org.gnome.settings-daemon.plugins.media-keys"
MEDIA_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"

# add_shortcut <id> <nome> <comando> <teclas>
add_shortcut() {
  local path="$MEDIA_PATH/zoren-$1/" list other
  if ! is_dry; then
    # Outro atalho já usa essas teclas (criado à mão): não duplica.
    list="$(gsettings get "$MEDIA_SCHEMA" custom-keybindings)"
    for other in $(grep -oE "/[^']+/" <<<"$list"); do
      [[ "$other" != "$path" &&
        "$(gsettings get "$MEDIA_SCHEMA.custom-keybinding:$other" binding)" == "'$4'" ]] && return 0
    done
  fi
  run gsettings set "$MEDIA_SCHEMA.custom-keybinding:$path" name "$2"
  run gsettings set "$MEDIA_SCHEMA.custom-keybinding:$path" command "$3"
  run gsettings set "$MEDIA_SCHEMA.custom-keybinding:$path" binding "$4"
  is_dry && return 0
  # Acrescenta à lista sem apagar os atalhos que já existem.
  list="$(gsettings get "$MEDIA_SCHEMA" custom-keybindings)"
  [[ "$list" == *"'$path'"* ]] && return 0
  run gsettings set "$MEDIA_SCHEMA" custom-keybindings "$(gvariant_append "$list" "$path")"
}

# gvariant_append <lista GVariant> <item>
gvariant_append() {
  local list="${1#@as }"
  list="${list%]}"
  [[ "$list" == "[" ]] && printf "['%s']" "$2" || printf "%s, '%s']" "$list" "$2"
}

install_gnome_shortcuts() {
  is_gnome || return "$RC_NOT_APPLICABLE"
  write_flameshot_gui
  add_shortcut flameshot "Flameshot GUI" "sh -c '$FLAMESHOT_GUI'" "<Control><Alt>p"
  add_shortcut opendeck "Open Deck" "opendeck" "Launch7"
  add_shortcut warp "Warp Terminal" "warp-terminal" "<Control><Super>t"
}

validate_gnome_shortcuts() {
  [[ "$(gsettings get "$MEDIA_SCHEMA" custom-keybindings)" != "@as []" ]]
}

# --- autostart -------------------------------------------------------------
module_register autostart label="Iniciar com o computador" category="Aparência" deps="base" \
  desc="Flameshot, OpenDeck e OpenLogi abrem junto com a sessão"

# autostart_entry <id> <nome> <comando>
autostart_entry() {
  write_user_file "$HOME/.config/autostart/$1.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$2
Exec=$3
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
}

install_autostart() {
  local found=0
  if command_exists flameshot || is_dry; then
    autostart_entry flameshot Flameshot flameshot
    found=1
  fi
  if command_exists opendeck || is_dry; then
    autostart_entry opendeck OpenDeck "opendeck --hide"
    found=1
  fi
  if command_exists openlogi-agent || is_dry; then
    run systemctl --user enable openlogi-agent.service
    found=1
  fi
  ((found)) || return "$RC_NOT_APPLICABLE"
}

validate_autostart() {
  ! command_exists flameshot || [[ -f "$HOME/.config/autostart/flameshot.desktop" ]]
}

# --- openlogi-config -------------------------------------------------------
module_register openlogi-config label="OpenLogi: perfil do mouse" category="Apps" parent="openlogi" deps="openlogi gnome-shortcuts" \
  desc="Botões, DPI e menu de ações do MX Master 3S (configs/openlogi.toml)"

OPENLOGI_CONFIG="$HOME/.config/openlogi/config.toml"

# O número de série não vai para o repositório: é lido do mouse desta máquina.
openlogi_mouse_serial() {
  openlogi list 2>/dev/null | awk '
    /\(mouse,/ { mouse = /MX Master 3S/; next }
    mouse && match($0, /serial=[[:alnum:]]+/) {
      print tolower(substr($0, RSTART + 7, RLENGTH - 7)); exit
    }'
}

# openlogi_config_rendered <número de série>
openlogi_config_rendered() {
  sed -e "s#__HOME__#$HOME#g" -e "s#__SERIAL__#$1#g" "$ZOREN_ROOT/configs/openlogi.toml"
}

# Espera alguns segundos o agente enxergar o mouse.
openlogi_wait_mouse() {
  local serial
  for _ in 1 2 3 4 5; do
    serial="$(openlogi_mouse_serial)"
    [[ -n "$serial" ]] && {
      printf '%s' "$serial"; return 0
    }
    sleep 2
  done
}

install_openlogi_config() {
  if is_dry; then
    log_dry "copiar configs/openlogi.toml para $OPENLOGI_CONFIG"; return 0
  fi
  local serial
  run systemctl --user start openlogi-agent.service || true
  serial="$(openlogi_wait_mouse)"
  if [[ -z "$serial" ]] && ui_can_ask; then
    ui_pause "Conecte o MX Master 3S (Bolt ou Bluetooth) e clique em OK."
    serial="$(openlogi_wait_mouse)"
  fi
  if [[ -z "$serial" ]]; then
    add_note "OpenLogi: MX Master 3S não encontrado. Conecte-o e rode o instalador de novo."
    return "$RC_NOT_APPLICABLE"
  fi
  # O agente regrava o arquivo: para antes de trocar.
  run systemctl --user stop openlogi-agent.service || true
  if [[ -f "$OPENLOGI_CONFIG" ]]; then
    run cp "$OPENLOGI_CONFIG" "$OPENLOGI_CONFIG.antes-do-zoren"
  fi
  openlogi_config_rendered "$serial" | write_user_file "$OPENLOGI_CONFIG"
  run chmod 600 "$OPENLOGI_CONFIG"
  run systemctl --user start openlogi-agent.service || true
}

validate_openlogi_config() { [[ -s "$OPENLOGI_CONFIG" ]]; }
