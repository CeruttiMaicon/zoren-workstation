#!/usr/bin/env bash
# shellcheck shell=bash
# Apps distribuídos como .deb nas releases do GitHub: sempre a última versão.
# "Instalado" só vale se a versão for a mais recente, então rodar de novo atualiza.

# gh_deb_installed <pacote> <dono/repo>
gh_deb_installed() {
  local current latest
  current="$(dpkg-query -W -f='${Version}' "$1" 2>/dev/null)" || return 1
  latest="$(github_latest_version "$2")"
  # Sem rede: considera instalado em vez de reinstalar às cegas.
  [[ -z "$latest" || "$current" == "$latest" ]]
}

# gh_deb_install <dono/repo> <nome do arquivo, com {v} no lugar da versão>
gh_deb_install() {
  local repo=$1 version file
  version="$(github_latest_version "$repo")"
  if [[ -z "$version" ]]; then
    is_dry || {
      log_error "Não consegui descobrir a última release de $repo."; return 1
    }
    version="<versão>"
  fi
  file="${2//\{v\}/$version}"
  install_deb_from_url "https://github.com/${repo}/releases/download/v${version}/${file}" app.deb
}

# --- opendeck --------------------------------------------------------------
module_register opendeck label="OpenDeck" category="Apps" deps="base" \
  desc="Controle de Stream Deck (nekename/OpenDeck)"

installed_opendeck() { gh_deb_installed opendeck nekename/OpenDeck; }

install_opendeck() {
  gh_deb_install nekename/OpenDeck "opendeck_{v}_${ARCH}.deb"
  # O pacote traz regras udev, mas não as recarrega.
  run_sudo udevadm control --reload-rules
  run_sudo udevadm trigger
  add_note "OpenDeck: se o Stream Deck já estava conectado, desconecte e conecte de novo."
}

validate_opendeck() { pkg_is_installed opendeck; }

# --- openlogi --------------------------------------------------------------
module_register openlogi label="OpenLogi" category="Apps" deps="base" \
  desc="Configuração de mouses e teclados Logitech (AprilNEA/OpenLogi)"

installed_openlogi() { gh_deb_installed openlogi AprilNEA/OpenLogi; }

install_openlogi() {
  gh_deb_install AprilNEA/OpenLogi "openlogi-v{v}-linux-${ARCH}.deb"
  run systemctl --user enable --now openlogi-agent.service ||
    add_note "OpenLogi: rode \`systemctl --user enable --now openlogi-agent.service\`."
}

validate_openlogi() { pkg_is_installed openlogi; }

# --- obsidian --------------------------------------------------------------
module_register obsidian label="Obsidian" category="Apps" deps="base" \
  desc="Notas em Markdown (.deb oficial)"

installed_obsidian() { gh_deb_installed obsidian obsidianmd/obsidian-releases; }

install_obsidian() {
  require_arch amd64 || return 1
  gh_deb_install obsidianmd/obsidian-releases "obsidian_{v}_amd64.deb"
}

validate_obsidian() { pkg_is_installed obsidian; }
