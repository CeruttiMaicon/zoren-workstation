#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2034  # variáveis globais usadas por outros arquivos (libs, módulos, install.sh)
# lib/system.sh — detecção do sistema e camada de abstração entre distros.
#
# Os módulos NUNCA chamam apt/dpkg diretamente: usam pkg_* e as variáveis
# DISTRO_* daqui. Para suportar outra família (dnf, pacman) basta implementar
# os pkg_* para o novo PKG_MANAGER.

OS_ID=""
OS_LIKE=""
OS_NAME=""
OS_VERSION=""
DISTRO_FAMILY=""   # debian (única suportada hoje)
DISTRO_BASE=""     # ubuntu | debian — define qual repositório de terceiros usar
DISTRO_CODENAME="" # codename do ubuntu/debian "de baixo" (mint/pop usam o do ubuntu)
DISTRO_LABEL=""    # nome amigável, ex.: "Kubuntu 26.10"
PKG_MANAGER=""
ARCH=""
DESKTOP=""

detect_system() {
  # ZOREN_OS_RELEASE existe para os testes apontarem para um arquivo de exemplo.
  local os_release="${ZOREN_OS_RELEASE:-/etc/os-release}"
  [[ -r "$os_release" ]] || die "$os_release não encontrado: sistema não suportado."

  eval "$(
    # shellcheck disable=SC1091
    # shellcheck disable=SC1090
    . "$os_release"
    printf 'OS_ID=%q OS_LIKE=%q OS_NAME=%q OS_VERSION=%q OS_CODENAME=%q OS_UBUNTU_CODENAME=%q OS_DEBIAN_CODENAME=%q' \
      "${ID:-}" "${ID_LIKE:-}" "${NAME:-}" "${VERSION_ID:-}" \
      "${VERSION_CODENAME:-}" "${UBUNTU_CODENAME:-}" "${DEBIAN_CODENAME:-}"
  )"

  DESKTOP="$(printf '%s' "${XDG_CURRENT_DESKTOP:-}" | tr '[:upper:]' '[:lower:]')"
  ARCH="$(dpkg --print-architecture 2>/dev/null || uname -m)"

  case " $OS_ID $OS_LIKE " in
    *" ubuntu "* | *" debian "*)
      DISTRO_FAMILY="debian"
      PKG_MANAGER="apt"
      ;;
    *) DISTRO_FAMILY="unsupported" ;;
  esac

  case " $OS_ID $OS_LIKE " in
    *" ubuntu "*) DISTRO_BASE="ubuntu" ;;
    *) DISTRO_BASE="debian" ;;
  esac

  if [[ "$DISTRO_BASE" == "ubuntu" ]]; then
    DISTRO_CODENAME="${OS_UBUNTU_CODENAME:-$OS_CODENAME}"
  else
    DISTRO_CODENAME="${OS_DEBIAN_CODENAME:-$OS_CODENAME}"
  fi

  DISTRO_LABEL="$OS_NAME $OS_VERSION"
  [[ "$OS_ID" == "ubuntu" && "$DESKTOP" == *kde* ]] && DISTRO_LABEL="Kubuntu $OS_VERSION"
  return 0
}

system_is_supported() { [[ "$DISTRO_FAMILY" == "debian" ]]; }
is_kde() { [[ "$DESKTOP" == *kde* ]]; }
is_gnome() { [[ "$DESKTOP" == *gnome* ]]; }
is_amd64() { [[ "$ARCH" == "amd64" ]]; }

# Aborta o módulo (return 1) se a arquitetura não for a esperada.
require_arch() {
  [[ "$ARCH" == "$1" ]] && return 0
  log_error "Arquitetura $ARCH não suportada (requer $1)."
  return 1
}

# ---------------------------------------------------------------------------
# Gerenciador de pacotes — implementação apt
# ---------------------------------------------------------------------------

pkg_update() {
  # Roda no máximo uma vez por execução (marcador em RUN_DIR, pois módulos
  # rodam em subshells). `force` ignora o marcador (após adicionar repositório).
  local marker="$RUN_DIR/apt-updated"
  if [[ "${1:-}" != "force" && -e "$marker" ]]; then return 0; fi
  # `apt-get update` devolve erro se UM repositório está quebrado, mesmo
  # atualizando os demais — por isso é aviso, não falha.
  run_sudo apt-get update || log_warn "apt-get update terminou com avisos (veja o log)."
  touch "$marker"
  return 0
}

pkg_is_installed() { dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q '^install ok installed'; }

# Todos os pacotes dados estão instalados?
pkgs_installed() {
  local p
  for p in "$@"; do pkg_is_installed "$p" || return 1; done
}

pkg_has_candidate() {
  local c
  # LC_ALL=C: em pt-BR o apt escreve "Candidato:".
  c="$(LC_ALL=C apt-cache policy "$1" 2>/dev/null | awk '/Candidate:/ {print $2}')"
  [[ -n "$c" && "$c" != "(none)" ]]
}

# Todo apt-get que altera pacotes passa por aqui. Quando um pacote traz uma nova
# versão de um arquivo de configuração alterado ou apagado, o dpkg pergunta o que
# fazer e, sem resposta, falha: mantenha o que já está no sistema.
# apt_get <subcomando> [argumentos...]
apt_get() {
  run_sudo env DEBIAN_FRONTEND=noninteractive apt-get "$1" -y "${@:2}" \
    -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold
}

# Instala só o que ainda falta.
pkg_install() {
  local missing=() p
  for p in "$@"; do pkg_is_installed "$p" || missing+=("$p"); done
  ((${#missing[@]})) || return 0
  pkg_update
  apt_get install "${missing[@]}"
}

# Instala se existir candidato; senão apenas avisa.
pkg_install_optional() {
  if pkg_has_candidate "$1" || [[ "$DRY_RUN" == 1 ]]; then
    pkg_install "$1"
  else
    log_warn "Pacote opcional '$1' indisponível nesta distro — ignorado."
  fi
}

pkg_remove() {
  local present=() p
  for p in "$@"; do pkg_is_installed "$p" && present+=("$p"); done
  ((${#present[@]})) || return 0
  apt_get remove "${present[@]}"
}

# Instala um .deb local resolvendo dependências (substitui `dpkg -i` +
# `apt --fix-broken install`).
pkg_install_deb() {
  apt_get install "$1"
}

# Adiciona um repositório apt de terceiros com chave dedicada (signed-by).
#   pkg_add_repo <nome> <url-da-chave> <linha-deb-com-@KEYRING@> [<url-chave-extra>...]
pkg_add_repo() {
  local name=$1 key_url=$2 line=$3; shift 3
  local keyring="/usr/share/keyrings/${name}.gpg" url cmd=""
  for url in "$key_url" "$@"; do cmd+="curl -fsSL '$url' || true ; "; done
  run_sh "{ $cmd } | $SUDO gpg --dearmor --yes -o '$keyring'"
  printf '%s\n' "${line//@KEYRING@/$keyring}" | write_root_file "/etc/apt/sources.list.d/${name}.list"
  pkg_update force
}
