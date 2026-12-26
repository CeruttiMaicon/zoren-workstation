#!/usr/bin/env bats
load helper

setup() { load_zoren; }

@test "dependências vêm antes, sem repetir as compartilhadas" {
  fake base
  fake a base
  fake b base
  fake c "a b"
  bats_run resolve_order c a
  [ "$status" -eq 0 ]
  [ "$(echo $output)" = "base a b c" ]
}

@test "módulo sem dependências" {
  fake solo
  [ "$(resolve_order solo)" = solo ]
}

@test "dependência inexistente é erro e não devolve ordem" {
  fake a fantasma
  bats_run resolve_order a
  [ "$status" -ne 0 ]
  [[ "$output" == *"Módulo desconhecido: 'fantasma'"* ]]
}

@test "ciclo é detectado" {
  fake a b
  fake b a
  bats_run resolve_order a
  [ "$status" -ne 0 ]
  [[ "$output" == *"circular"* ]]
}

@test "composer real puxa php e base antes" {
  modules_load
  [ "$(echo $(resolve_order composer))" = "base php composer" ]
}

@test "falha na dependência bloqueia os dependentes, em cadeia" {
  fake a "" false
  fake b a
  fake c b
  engine installer_run_all a b c
  [ "${RESULT[a]}" = failed ]
  [ "${RESULT[b]}" = blocked ]
  [ "${RESULT[c]}" = blocked ]
  [ "$(cat "$CALLS")" = a ]
}

@test "dependência já instalada não é reinstalada" {
  fake a
  fake b a
  installed_a() { true; }
  engine installer_run_all a b
  [ "${RESULT[a]}" = present ]
  [ "${RESULT[b]}" = ok ]
  [ "$(cat "$CALLS")" = b ]
}
