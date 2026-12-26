#!/usr/bin/env bats
load helper

setup() {
  load_zoren
  modules_load
  profiles_load
}

@test "cada perfil real resolve, sem repetidos e com dependências antes" {
  local p m d vistos
  for p in "${PROFILE_IDS[@]}"; do
    vistos=" "
    for m in $(resolve_order ${PROFILE_MODULES[$p]}); do
      [[ "$vistos" != *" $m "* ]] || {
        echo "$p repete $m"
        false
      }
      for d in ${MOD_DEPS[$m]}; do
        [[ "$vistos" == *" $d "* ]] || {
          echo "$p: $m antes de $d"
          false
        }
      done
      vistos+="$m "
    done
    [ "$vistos" != " " ]
  done
}

@test "perfil inexistente é recusado" {
  bats_run env HOME="$HOME" "$ROOT/install.sh" --dry-run -y --profile nao-existe
  [ "$status" -ne 0 ]
  [[ "$output" == *"Perfil desconhecido"* ]]
}

@test "módulo inexistente em perfil impede a resolução" {
  bats_run resolve_order git modulo-que-nao-existe
  [ "$status" -ne 0 ]
}

@test "módulo pedido duas vezes entra uma só" {
  [ "$(resolve_order git git | grep -cx git)" -eq 1 ]
}
