#!/usr/bin/env bats
load helper

@test "falha na instalação bloqueia o dependente e não os independentes" {
  echo "127.0.0.1 php.new" | sudo tee -a /etc/hosts >/dev/null
  run zoren --modules composer,node
  echo "$output" | tail -30
  [ "$status" -ne 0 ]
  [[ "$output" == *"✗ PHP"* && "$output" == *"⊘ Composer"* && "$output" == *"✓ Node.js"* ]]
}

@test "corrigida a causa, a nova tentativa instala" {
  sudo sh -c 'grep -v php.new /etc/hosts >/tmp/hosts; cat /tmp/hosts >/etc/hosts'
  run zoren --modules composer
  echo "$output" | tail -30
  [ "$status" -eq 0 ]
  composer --version
}

@test "download indisponível falha o Composer" {
  # O php.new já traz o Composer: sem ele, o módulo baixa do site oficial.
  rm "$HOME/.config/herd-lite/bin/composer"
  echo "127.0.0.1 getcomposer.org" | sudo tee -a /etc/hosts >/dev/null
  run zoren --modules composer
  echo "$output" | tail -30
  [ "$status" -ne 0 ]
  [[ "$output" == *"✗ Composer"* ]]
  ! command -v composer
  sudo sh -c 'grep -v getcomposer.org /etc/hosts >/tmp/hosts; cat /tmp/hosts >/etc/hosts'
  run zoren --modules composer
  [ "$status" -eq 0 ]
  composer --version
}

@test "instalação quebrada depois não passa como já instalada" {
  local php="$HOME/.config/herd-lite/bin/php"
  mv "$php" "$php.ok"
  printf '#!/bin/sh\nexit 1\n' >"$php"
  chmod +x "$php"
  run zoren --modules php
  [ "$status" -ne 0 ]
  [[ "$output" == *"já instalado, mas a validação falhou"* ]]
  mv "$php.ok" "$php"
  run zoren --modules php
  [ "$status" -eq 0 ]
}
