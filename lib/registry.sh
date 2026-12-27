#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2034  # variáveis globais usadas por outros arquivos (libs, módulos, install.sh)
# lib/registry.sh — registro de módulos, perfis e resolução de dependências.

declare -ga MODULE_IDS=()
declare -gA MOD_LABEL=() MOD_CATEGORY=() MOD_DEPS=() MOD_DESC=() MOD_CMD=() MOD_HIDDEN=() MOD_PARENT=()
declare -ga PROFILE_IDS=()
declare -gA PROFILE_NAME=() PROFILE_DESC=() PROFILE_MODULES=()

# module_register <id> label="..." category="..." deps="a b" cmd="bin" desc="..." [hidden=1]
#   cmd    → binário usado para detectar "já instalado" (alternativa: definir
#            a função installed_<id>)
#   parent → listado logo abaixo desse módulo, como item dele
#   hidden → não aparece no checklist (ex.: módulo base, sempre implícito)
module_register() {
  local id=$1 kv; shift
  MODULE_IDS+=("$id")
  for kv in "$@"; do
    case $kv in
      label=*) MOD_LABEL[$id]=${kv#*=} ;;
      category=*) MOD_CATEGORY[$id]=${kv#*=} ;;
      deps=*) MOD_DEPS[$id]=${kv#*=} ;;
      desc=*) MOD_DESC[$id]=${kv#*=} ;;
      cmd=*) MOD_CMD[$id]=${kv#*=} ;;
      hidden=*) MOD_HIDDEN[$id]=${kv#*=} ;;
      parent=*) MOD_PARENT[$id]=${kv#*=} ;;
      *) log_warn "module_register $id: campo desconhecido '$kv'" ;;
    esac
  done
  : "${MOD_LABEL[$id]:=$id}" "${MOD_CATEGORY[$id]:=Outros}" "${MOD_DEPS[$id]:=}"
}

# Ordem de exibição das categorias (as não listadas vêm depois, em ordem alfabética).
# A ordem do menu é a ordem de instalação. "Contas" tem o 1Password, com as
# senhas e a chave SSH; "Início" tem o navegador e, logo depois, o Spotify (que
# entra por ele), para já ouvir música enquanto o resto instala.
CATEGORY_ORDER=(Contas Início Sistema Segurança Dev Shell Apps Editores Aparência Games Projetos IA)

# Imprime os ids visíveis ordenados por categoria e depois por rótulo.
modules_sorted() {
  local id cat idx parent
  for id in "${MODULE_IDS[@]}"; do
    [[ "${MOD_HIDDEN[$id]:-}" == 1 ]] && continue
    cat="${MOD_CATEGORY[$id]}"
    idx=99
    for i in "${!CATEGORY_ORDER[@]}"; do [[ "${CATEGORY_ORDER[$i]}" == "$cat" ]] && idx=$i; done
    # Filhos ordenam pelo rótulo do pai, para ficarem logo abaixo dele.
    parent="${MOD_PARENT[$id]:-}"
    if [[ -n "$parent" ]]; then
      printf '%02d|%s|%s|1|%s|%s\n' "$idx" "$cat" "${MOD_LABEL[$parent]}" "${MOD_LABEL[$id]}" "$id"
    else
      printf '%02d|%s|%s|0||%s\n' "$idx" "$cat" "${MOD_LABEL[$id]}" "$id"
    fi
  done | sort -t'|' -k1,1n -k2,2 -k3,3 -k4,4n -k5,5 | cut -d'|' -f6
}

module_exists() { [[ -n "${MOD_LABEL[$1]+x}" ]]; }
module_fn() { printf '%s' "${1//-/_}"; } # docker-compose → docker_compose

# Carrega todos os módulos (cada arquivo só registra metadados e define funções).
modules_load() {
  local f
  for f in "$ZOREN_ROOT"/modules/*.sh; do
    # shellcheck disable=SC1090
    source "$f"
  done
}

# Perfis: arquivos em profiles/*.conf com PROFILE_NAME, PROFILE_DESC, PROFILE_MODULES=(...)
profiles_load() {
  local f id
  for f in "$ZOREN_ROOT"/profiles/*.conf; do
    [[ -e "$f" ]] || continue
    id="$(basename "$f" .conf)"
    # Subshell: o arquivo não polui o ambiente.
    PROFILE_IDS+=("$id")
    PROFILE_NAME[$id]="$(bash -c 'source "$1"; printf %s "$PROFILE_NAME"' _ "$f")"
    PROFILE_DESC[$id]="$(bash -c 'source "$1"; printf %s "$PROFILE_DESC"' _ "$f")"
    PROFILE_MODULES[$id]="$(bash -c 'source "$1"; printf "%s " "${PROFILE_MODULES[@]}"' _ "$f")"
  done
}

# resolve_order <id>... → imprime os ids em ordem de instalação (dependências
# primeiro, sem repetição). Erro (return 1) em módulo desconhecido ou ciclo.
resolve_order() {
  local -A state=() # 1 = visitando, 2 = concluído
  local -a order=()
  local id rc=0

  _visit() {
    local m=$1 d
    module_exists "$m" || {
      log_error "Módulo desconhecido: '$m'"; return 1
    }
    case "${state[$m]:-}" in 2) return 0 ;; 1)
      log_error "Dependência circular em '$m'"; return 1
      ;;
    esac
    state[$m]=1
    for d in ${MOD_DEPS[$m]}; do _visit "$d" || return 1; done
    state[$m]=2
    order+=("$m")
  }

  for id in "$@"; do _visit "$id" || rc=1; done
  ((rc == 0)) && printf '%s\n' "${order[@]}"
  return "$rc"
}

# Do conjunto resolvido, quais NÃO foram escolhidos pelo usuário (puxados por dependência)?
#   deps_added <resolvidos (string)> <escolhidos...>
deps_added() {
  local resolved=$1; shift
  local id chosen=" $* "
  for id in $resolved; do
    [[ "$chosen" == *" $id "* ]] || printf '%s\n' "$id"
  done
}
