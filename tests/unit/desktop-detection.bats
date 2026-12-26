#!/usr/bin/env bats
load helper

setup() {
  load_zoren
  export ZOREN_OS_RELEASE="$FIXTURES/distributions/ubuntu-24.04"
}

# desktop <valor de XDG_CURRENT_DESKTOP> → "gnome=? kde=?"
desktop() {
  XDG_CURRENT_DESKTOP="$1" detect_system
  local g=0 k=0
  is_gnome && g=1
  is_kde && k=1
  echo "gnome=$g kde=$k"
}

@test "GNOME do Ubuntu" { [ "$(desktop ubuntu:GNOME)" = "gnome=1 kde=0" ]; }
@test "KDE Plasma" { [ "$(desktop KDE)" = "gnome=0 kde=1" ]; }
@test "Cinnamon não é GNOME nem KDE" { [ "$(desktop X-Cinnamon)" = "gnome=0 kde=0" ]; }
@test "COSMIC não é GNOME nem KDE" { [ "$(desktop COSMIC)" = "gnome=0 kde=0" ]; }
@test "XFCE não é GNOME nem KDE" { [ "$(desktop XFCE)" = "gnome=0 kde=0" ]; }
@test "ambiente desconhecido" { [ "$(desktop Alguma)" = "gnome=0 kde=0" ]; }

@test "sem ambiente gráfico" {
  unset XDG_CURRENT_DESKTOP
  detect_system
  [ -z "$DESKTOP" ]
  ! is_gnome && ! is_kde
}

@test "só XDG_CURRENT_DESKTOP decide, mesmo com DESKTOP_SESSION diferente" {
  DESKTOP_SESSION=plasma bats_run desktop GNOME
  [ "$output" = "gnome=1 kde=0" ]
}
