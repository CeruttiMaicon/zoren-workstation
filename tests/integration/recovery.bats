#!/usr/bin/env bats
load helper

@test "falha na instalação bloqueia o dependente e não os independentes" {
  # apt-get falso, antes do verdadeiro no PATH do sudo, que recusa o PHP.
  printf '#!/bin/sh\ncase "$*" in *php*) echo "falha simulada" >&2; exit 100;; esac\nexec /usr/bin/apt-get "$@"\n' |
    sudo tee /usr/local/sbin/apt-get >/dev/null
  sudo chmod +x /usr/local/sbin/apt-get
  run zoren --modules composer,node
  echo "$output" | tail -30
  [ "$status" -ne 0 ]
  [[ "$output" == *"✗ PHP"* && "$output" == *"⊘ Composer"* && "$output" == *"✓ Node.js"* ]]
  grep -q "falha simulada" "$HOME/.zoren-workstation/logs/install.log"
}

@test "download indisponível falha o Composer" {
  sudo rm /usr/local/sbin/apt-get
  echo "127.0.0.1 getcomposer.org" | sudo tee -a /etc/hosts >/dev/null
  run zoren --modules composer
  echo "$output" | tail -30
  [ "$status" -ne 0 ]
  [[ "$output" == *"✓ PHP"* && "$output" == *"✗ Composer"* ]]
  ! command -v composer
}

@test "corrigida a causa, a nova tentativa instala" {
  sudo sh -c 'grep -v getcomposer.org /etc/hosts >/tmp/hosts; cat /tmp/hosts >/etc/hosts'
  run zoren --modules composer
  [ "$status" -eq 0 ]
  composer --version
}

@test "instalação quebrada depois não passa como já instalada" {
  printf '#!/bin/sh\nexit 1\n' | sudo tee /usr/local/bin/php >/dev/null
  sudo chmod +x /usr/local/bin/php
  run zoren --modules php
  [ "$status" -ne 0 ]
  [[ "$output" == *"já instalado, mas a validação falhou"* ]]
  sudo rm /usr/local/bin/php
  run zoren --modules php
  [ "$status" -eq 0 ]
}
