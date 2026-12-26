#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo docker — Docker Engine + Buildx + Compose v2 pelo repositório oficial.
#
# Por que o script antigo falhava "inteiro" mas funcionava "por partes":
#   • `newgrp docker &&` abre um shell NOVO e bloqueia o script até você sair
#     dele; o que vinha depois só rodava no `exit`. Aqui usamos usermod e
#     avisamos para relogar (ou `newgrp docker` manualmente).
#   • faltava `-y` no apt install do Docker (pergunta e trava sem tty).
#   • `systemctl status` abre um pager e trava; usamos `is-active`.
#   • o repositório do Docker pode ainda não ter o codename de um Ubuntu novo
#     (ex.: 26.10): fazemos fallback para o último codename suportado.

module_register docker label="Docker" category="Dev" deps="base" cmd="docker" \
  desc="Docker Engine, Buildx e Compose v2"

DOCKER_FALLBACK_SUITE_UBUNTU="noble"
DOCKER_FALLBACK_SUITE_DEBIAN="bookworm"
DOCKER_PACKAGES=(docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin)

# Escolhe o "suite" do repositório: o da distro se existir, senão o fallback.
docker_suite() {
  local base_url="https://download.docker.com/linux/$DISTRO_BASE" suite="$DISTRO_CODENAME" fb
  fb="$DOCKER_FALLBACK_SUITE_UBUNTU"
  [[ "$DISTRO_BASE" == debian ]] && fb="$DOCKER_FALLBACK_SUITE_DEBIAN"
  if curl -fsI --connect-timeout 10 "$base_url/dists/$suite/Release" >/dev/null 2>&1; then
    printf '%s' "$suite"
  else
    log_warn "Docker ainda não publica repositório para '$suite'; usando '$fb'." >&2
    printf '%s' "$fb"
  fi
}

install_docker() {
  local suite
  # Pacotes conflitantes de outras origens
  pkg_remove docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc

  suite="$(docker_suite)"
  run_sudo install -m 0755 -d /etc/apt/keyrings
  run_sh "curl -fsSL https://download.docker.com/linux/$DISTRO_BASE/gpg | $SUDO tee /etc/apt/keyrings/docker.asc >/dev/null"
  run_sudo chmod a+r /etc/apt/keyrings/docker.asc

  write_root_file /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/$DISTRO_BASE
Suites: $suite
Components: stable
Architectures: $ARCH
Signed-By: /etc/apt/keyrings/docker.asc
EOF
  pkg_update force
  pkg_install "${DOCKER_PACKAGES[@]}"

  run_sudo systemctl enable --now docker
  run_sudo usermod -aG docker "${USER:-$(id -un)}"

  add_note "Docker: quando a instalação terminar, saia da sessão e entre de novo para usar o docker sem sudo. Não precisa rodar o instalador de novo."
}

validate_docker() {
  docker --version >/dev/null &&
    docker compose version >/dev/null &&
    systemctl is-active --quiet docker &&
    $SUDO docker info >/dev/null 2>&1
}
