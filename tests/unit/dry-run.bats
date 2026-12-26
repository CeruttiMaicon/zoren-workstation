#!/usr/bin/env bats
load helper

# Comandos que mudam o sistema viram armadilhas: se o dry-run chamar um deles,
# fica registrado em $TRAP.
setup() {
  load_zoren
  TRAP="$BATS_TEST_TMPDIR/trap"
  BIN="$BATS_TEST_TMPDIR/bin"
  mkdir -p "$BIN"
  local c
  for c in sudo apt-get apt add-apt-repository dpkg-reconfigure snap flatpak systemctl usermod chsh \
    gsettings dconf wget tee install gpg setsid npm pnpm ollama code; do
    printf '#!/bin/sh\necho "%s $*" >>"%s"\nexit 0\n' "$c" "$TRAP" >"$BIN/$c"
  done
  # git: ler a configuração é permitido; o resto, não.
  printf '#!/bin/sh\nif [ "$1" = config ]; then case "$*" in *--get*) exit 1;; esac; [ $# -le 3 ] && exit 1; fi\necho "git $*" >>"%s"\n' \
    "$TRAP" >"$BIN/git"
  # curl: ler é permitido (consultar versão), gravar arquivo não.
  printf '#!/bin/sh\ncase " $* " in *" -o /dev/null "*|*" -fsI "*) exit 1;; *" -o "*) echo "curl $*" >>"%s";; esac\nexit 1\n' \
    "$TRAP" >"$BIN/curl"
  chmod +x "$BIN"/*
}

# Fotografia do HOME, fora o diretório de log do próprio instalador.
snapshot() { (cd "$HOME" && find . -path ./.zoren-workstation -prune -o -print | sort); }

dry() {
  PATH="$BIN:$PATH" XDG_CURRENT_DESKTOP="${DESK:-ubuntu:GNOME}" "$ROOT/install.sh" --dry-run -y "$@"
}

@test "todos os módulos juntos não executam nada nem criam arquivos" {
  modules_load
  local todos
  todos="$(
    IFS=,
    echo "${MODULE_IDS[*]}"
  )"
  printf 'meu\n' >"$HOME/.bashrc"
  local antes
  antes="$(snapshot)"
  bats_run dry --force --modules "$todos"
  echo "$output" | tail -30
  [ "$status" -eq 0 ]
  cat "$TRAP" 2>/dev/null || true
  [ ! -s "$TRAP" ]
  [ "$(snapshot)" = "$antes" ]
  [ "$(cat "$HOME/.bashrc")" = meu ]
}

@test "o mesmo no KDE" {
  DESK=KDE bats_run dry --force --modules kde,zsh,fonts
  [ "$status" -eq 0 ]
  [ ! -s "$TRAP" ]
}

@test "OpenLogi com o mouse conectado só simula" {
  printf '#!/bin/sh\necho "  slot 2 MX Master (mouse, y)"\necho "  ext=00 serial=ABC123 unit_id=0"\n' >"$BIN/openlogi"
  chmod +x "$BIN/openlogi"
  bats_run dry --force --modules openlogi-config
  echo "$output"
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/.config/openlogi/config.toml" ]
}

@test "helpers de escrita não tocam em disco no dry-run" {
  DRY_RUN=1
  echo x | write_user_file "$HOME/a/b"
  echo x | write_root_file "$BATS_TEST_TMPDIR/root-file"
  echo x | shell_snippet teste
  ensure_dir "$HOME/dir"
  json_merge "$HOME/c.json" '{"a":1}'
  run_sh "echo x >$HOME/pipe"
  run_sudo touch "$HOME/sudo"
  [ -z "$(ls -A "$HOME")" ]
  [ ! -e "$BATS_TEST_TMPDIR/root-file" ]
}

@test "módulo que falha no dry-run aparece como falha" {
  fake a "" false
  DRY_RUN=1
  engine installer_run_module a
  [ "${RESULT[a]}" = failed ]
}
