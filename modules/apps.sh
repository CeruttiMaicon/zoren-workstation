#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos de apps simples: spotify, tailscale, flameshot, inkscape.

# --- spotify ---------------------------------------------------------------
# A Spotify já rotacionou a chave do repositório; importamos as duas
# (a antiga é ignorada se a URL deixar de existir).
module_register spotify label="Spotify" category="Início" deps="base" cmd="spotify" \
  desc="Spotify (repositório oficial)"

install_spotify() {
  pkg_add_repo spotify \
    "https://download.spotify.com/debian/pubkey_C85668DF69375001.gpg" \
    "deb [signed-by=@KEYRING@] https://repository.spotify.com stable non-free" \
    "https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.asc"
  pkg_install spotify-client
}

validate_spotify() { command_exists spotify; }

# --- tailscale -------------------------------------------------------------
module_register tailscale label="Tailscale" category="Apps" deps="base" cmd="tailscale" \
  desc="VPN mesh (instalador oficial)"

install_tailscale() {
  run_sh "curl -fsSL https://tailscale.com/install.sh | sh"
  add_note "Tailscale: rode \`sudo tailscale up\` para autenticar esta máquina."
}

validate_tailscale() { tailscale version >/dev/null; }

# --- flameshot -------------------------------------------------------------
module_register flameshot label="Flameshot" category="Apps" deps="base" cmd="flameshot" \
  desc="Capturas de tela com anotações"

install_flameshot() { pkg_install flameshot; }
validate_flameshot() { command_exists flameshot; }

# --- inkscape --------------------------------------------------------------
module_register inkscape label="Inkscape" category="Apps" deps="base" cmd="inkscape" \
  desc="Editor de gráficos vetoriais"

install_inkscape() { pkg_install inkscape; }
validate_inkscape() { command_exists inkscape; }

# --- btop ------------------------------------------------------------------
module_register btop label="btop" category="Shell" deps="base" cmd="btop" \
  desc="Monitor de processos e recursos no terminal"

install_btop() { pkg_install btop; }
validate_btop() { command_exists btop; }

# --- obs -------------------------------------------------------------------
module_register obs label="OBS Studio" category="Apps" deps="base" cmd="obs" \
  desc="Gravação e transmissão de tela (PPA oficial no Ubuntu), com FFmpeg"

install_obs() {
  pkg_install ffmpeg
  # O PPA é só para Ubuntu e derivados; no Debian vale o pacote da distro.
  if [[ "$DISTRO_BASE" == ubuntu ]]; then
    run_sudo add-apt-repository -y ppa:obsproject/obs-studio
    pkg_update force
  fi
  pkg_install obs-studio
}

validate_obs() { command_exists obs && command_exists ffmpeg; }

# --- vlc -------------------------------------------------------------------
module_register vlc label="VLC (completo)" category="Apps" deps="base" cmd="vlc" \
  desc="Player de vídeo com codecs extras, como player padrão de vídeos"

VLC_MIME_TYPES=(video/mp4 video/x-matroska video/webm video/x-msvideo video/quicktime video/mpeg
  video/ogg video/x-flv video/x-ms-wmv video/3gpp video/mp2t)

install_vlc() {
  pkg_install vlc
  pkg_install_optional vlc-plugin-access-extra
  pkg_install_optional libavcodec-extra
  if command_exists xdg-mime || is_dry; then
    run xdg-mime default vlc.desktop "${VLC_MIME_TYPES[@]}"
  fi
}

validate_vlc() { command_exists vlc; }

# --- insomnia --------------------------------------------------------------
# As releases do Insomnia usam a tag "core@X.Y.Z", não "vX.Y.Z".
INSOMNIA_REPO="Kong/insomnia"

insomnia_latest() {
  local tag
  tag="$(github_latest_version "$INSOMNIA_REPO")"
  [[ "$tag" == core@* ]] && printf '%s\n' "${tag#core@}"
  return 0
}

module_register insomnia label="Insomnia" category="Dev" deps="base" \
  desc="Cliente de API (.deb oficial, última versão)"

installed_insomnia() {
  local current latest
  current="$(dpkg-query -W -f='${Version}' insomnia 2>/dev/null)" || return 1
  latest="$(insomnia_latest)"
  # Sem rede: considera instalado em vez de reinstalar às cegas.
  [[ -z "$latest" || "$current" == "$latest" ]]
}

install_insomnia() {
  require_arch amd64 || return 1
  local version
  version="$(insomnia_latest)"
  if [[ -z "$version" ]]; then
    is_dry || {
      log_error "Não consegui descobrir a última release do Insomnia."
      return 1
    }
    version="<versão>"
  fi
  install_deb_from_url \
    "https://github.com/$INSOMNIA_REPO/releases/download/core@$version/Insomnia.Core-$version.deb" insomnia.deb
}

validate_insomnia() { pkg_is_installed insomnia; }
