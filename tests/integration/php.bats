#!/usr/bin/env bats
load helper

@test "instala PHP e Composer, com PHP antes" {
  run zoren --modules composer
  echo "$output" | tail -30
  [ "$status" -eq 0 ]
  [[ "$output" == *"▶ PHP"*"▶ Composer"* ]]
}

@test "PHP é o 8.5 do php.new, com as extensões" {
  [ "$(command -v php)" = "$HOME/.config/herd-lite/bin/php" ]
  php --version | grep -q "PHP 8.5"
  for ext in mbstring xml curl zip bcmath gd intl mysqli pgsql sqlite3; do
    php -m | grep -ix "$ext"
  done
}

@test "Composer responde" {
  run composer --version
  [ "$status" -eq 0 ]
  [[ "$output" == *"Composer version 2"* ]]
}

@test "reinstalar não muda o sistema" {
  assert_idempotent composer
}

@test "rodar de novo só confere o que já existe" {
  run zoren --modules composer
  [ "$status" -eq 0 ]
  [[ "$output" == *"PHP já instalado"* && "$output" == *"Composer já instalado"* ]]
}
