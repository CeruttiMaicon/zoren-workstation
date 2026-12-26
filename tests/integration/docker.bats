#!/usr/bin/env bats
load helper

# Impressão digital publicada pelo Docker para a chave do repositório apt.
DOCKER_KEY=9DC858229FC7DD38854AE2D88D81803C0EBFCD88

@test "repositório indisponível: falha sem falso positivo" {
  echo "127.0.0.1 download.docker.com" | sudo tee -a /etc/hosts >/dev/null
  run zoren --modules docker
  echo "$output" | tail -30
  [ "$status" -ne 0 ]
  [[ "$output" == *"✗ Docker"* ]]
  ! command -v docker
}

@test "voltando o repositório, a nova tentativa instala" {
  sudo sh -c 'grep -v download.docker.com /etc/hosts >/tmp/hosts; cat /tmp/hosts >/etc/hosts'
  run zoren --modules docker
  echo "$output" | tail -30
  [ "$status" -eq 0 ]
}

@test "CLI, Compose e daemon funcionam" {
  docker --version
  docker compose version
  systemctl is-active docker
  sudo docker info >/dev/null
  [[ " $(id -nG tester) " == *" docker "* ]]
}

@test "repositório com a chave certa, distribuição e arquitetura" {
  local src=/etc/apt/sources.list.d/docker.sources
  grep -qx "Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")" "$src"
  grep -qx "Architectures: $(dpkg --print-architecture)" "$src"
  sudo apt-get install -y -qq gnupg >/dev/null
  [ "$(gpg --show-keys --with-colons /etc/apt/keyrings/docker.asc | awk -F: '/^fpr/ {print $10; exit}')" = "$DOCKER_KEY" ]
}

@test "o pacote veio do repositório do Docker" {
  LC_ALL=C apt-cache policy docker-ce | grep -A1 '\*\*\*' | grep -q download.docker.com
}

@test "reinstalar não muda o sistema nem duplica o repositório" {
  assert_idempotent docker
  [ "$(grep -rl download.docker.com /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null | wc -l)" -eq 1 ]
  run sudo apt-get update
  [[ "$output" != *"configured multiple times"* ]]
}

@test "daemon parado é acusado, sem reinstalar por conta própria" {
  sudo systemctl stop docker.socket docker.service
  run zoren --modules docker
  [ "$status" -ne 0 ]
  [[ "$output" == *"--force"* ]]
  sudo systemctl start docker
  run zoren --modules docker
  [ "$status" -eq 0 ]
}
