#!/usr/bin/env bash
# shellcheck shell=bash
# Passos de login: abre o aplicativo depois de instalado e espera você entrar.
# Cada um vem depois do login no Chrome, onde a autenticação costuma abrir.
# Não há como confirmar o login de fora: um marcador evita perguntar de novo.

LOGIN_STATE="$HOME/.zoren-workstation/logins"

# app_login <id> <nome> <comando>
app_login() {
  if ! is_dry && ! ui_can_ask; then
    add_note "$2: abra o aplicativo e faça login."
    return "$RC_NOT_APPLICABLE"
  fi
  open_app "$3"
  ui_pause "Passo manual no $2:

  Faça login no aplicativo que acabou de abrir.

Depois clique em OK."
  run mkdir -p "$LOGIN_STATE"
  run touch "$LOGIN_STATE/$1"
}

module_register spotify-login label="Spotify: login" category="Início" parent="spotify" deps="chrome-login spotify" \
  desc="Abre o Spotify para você entrar na conta"
installed_spotify_login() { [[ -f "$LOGIN_STATE/spotify" ]]; }
install_spotify_login() { app_login spotify Spotify spotify; }
validate_spotify_login() { installed_spotify_login; }

module_register warp-login label="Warp: login" category="Apps" parent="warp" deps="chrome-login warp" \
  desc="Abre o Warp Terminal para você entrar na conta"
installed_warp_login() { [[ -f "$LOGIN_STATE/warp" ]]; }
install_warp_login() { app_login warp "Warp Terminal" warp-terminal; }
validate_warp_login() { installed_warp_login; }

module_register orca-login label="Orca: login" category="Editores" parent="orca" deps="chrome-login orca" \
  desc="Abre o Orca IDE para você entrar na conta"
installed_orca_login() { [[ -f "$LOGIN_STATE/orca" ]]; }
# Caminho do aplicativo (o mesmo do ícone): o "orca-ide" do PATH é só a linha de
# comando e não abre janela; o "orca" do Ubuntu é o leitor de tela.
install_orca_login() { app_login orca "Orca IDE" /opt/Orca/orca-ide; }
validate_orca_login() { installed_orca_login; }

module_register discord-login label="Discord: login" category="Games" parent="discord" deps="chrome-login discord" \
  desc="Abre o Discord para você entrar na conta"
installed_discord_login() { [[ -f "$LOGIN_STATE/discord" ]]; }
install_discord_login() { app_login discord Discord discord; }
validate_discord_login() { installed_discord_login; }
