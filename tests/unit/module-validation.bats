#!/usr/bin/env bats
load helper

setup() { load_zoren; }

@test "todo módulo real tem install_, validate_, rótulo e categoria" {
  modules_load
  local id fn faltas=""
  for id in "${MODULE_IDS[@]}"; do
    fn="$(module_fn "$id")"
    declare -F "install_$fn" >/dev/null || faltas+=" install_$fn"
    declare -F "validate_$fn" >/dev/null || faltas+=" validate_$fn"
    [ "${MOD_CATEGORY[$id]}" != Outros ] || faltas+=" categoria:$id"
  done
  echo "$faltas"
  [ -z "$faltas" ]
}

@test "ids de módulo não se repetem" {
  modules_load
  [ -z "$(printf '%s\n' "${MODULE_IDS[@]}" | sort | uniq -d)" ]
}

@test "metadados ausentes recebem padrão" {
  module_register cru
  [ "${MOD_LABEL[cru]}" = cru ]
  [ "${MOD_CATEGORY[cru]}" = Outros ]
  [ -z "${MOD_DEPS[cru]}" ]
}

@test "módulo oculto não aparece no checklist" {
  module_register visivel label=V
  module_register oculto label=O hidden=1
  [ "$(modules_sorted)" = visivel ]
}

@test "install sem função é falha, não sucesso" {
  module_register semfn label=S
  engine installer_run_module semfn
  [ "${RESULT[semfn]}" = failed ]
}

@test "validate sem função é falha" {
  module_register semval label=S
  install_semval() { true; }
  engine installer_run_module semval
  [ "${RESULT[semval]}" = failed ]
}

@test "validação que falha marca o módulo como falho" {
  fake a "" true false
  engine installer_run_module a
  [ "${RESULT[a]}" = failed ]
  [ "${REASON[a]}" = "validação falhou" ]
}

@test "módulo que não se aplica é ignorado, sem falhar" {
  fake a "" 'return 10'
  engine installer_run_module a
  [ "${RESULT[a]}" = skipped ]
}

@test "--force reinstala o que já está instalado" {
  fake a
  installed_a() { true; }
  FORCE=1
  engine installer_run_module a
  [ "${RESULT[a]}" = ok ]
}

@test "comando presente mas quebrado não passa como já instalado" {
  printf '#!/bin/sh\nexit 1\n' >"$BATS_TEST_TMPDIR/quebrado"
  chmod +x "$BATS_TEST_TMPDIR/quebrado"
  PATH="$BATS_TEST_TMPDIR:$PATH"
  module_register q label=Q cmd=quebrado
  install_q() { echo q >>"$BATS_TEST_TMPDIR/instalou"; }
  validate_q() { quebrado; }
  engine installer_run_module q
  [ "${RESULT[q]}" = failed ]
  [[ "${REASON[q]}" == *--force* ]]
  [ ! -e "$BATS_TEST_TMPDIR/instalou" ]
}

@test "no dry-run o já instalado não é validado" {
  module_register p label=P cmd=sh
  install_p() { true; }
  validate_p() { false; }
  DRY_RUN=1
  engine installer_run_module p
  [ "${RESULT[p]}" = present ]
}
