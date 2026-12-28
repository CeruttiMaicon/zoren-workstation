#!/usr/bin/env bash
# Zoren Workstation — provisiona uma workstation Linux após instalação limpa.
#
#   curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash
#   curl -fsSL https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash -s -- --dry-run
#   wget -qO- https://ceruttimaicon.js.org/zoren-workstation/install.sh | bash
#   ./install.sh --help
#
# Este arquivo serve a dois papéis:
#   1. Bootstrap: executado via curl/pipe (sem a pasta lib/ ao lado), baixa o
#      projeto completo e se reexecuta a partir dele.
#   2. Orquestrador: carrega libs, módulos e perfis; escolhe o que instalar;
#      executa; imprime o relatório.
#
# Sem `set -e` de propósito: uma falha num módulo não pode abortar o resto.
# Cada módulo roda em subshell com `set -e` próprio (veja lib/installer.sh).
# shellcheck disable=SC2034  # FORCE, VERBOSE, RUN_STARTED... são lidas pelas libs carregadas via source
set -uo pipefail

ZOREN_VERSION="1.1.0"
ZOREN_REPO="${ZOREN_REPO:-CeruttiMaicon/zoren-workstation}" # dono/repositório no GitHub
ZOREN_REF="${ZOREN_REF:-main}"                              # branch ou tag
ZOREN_HOME="${ZOREN_HOME:-$HOME/.zoren-workstation}"

# ---------------------------------------------------------------------------
# 1. Bootstrap (execução remota)
# ---------------------------------------------------------------------------
bootstrap() {
  local fetch
  if command -v curl >/dev/null 2>&1; then
    fetch=(curl -fsSL --retry 3)
  elif command -v wget >/dev/null 2>&1; then
    fetch=(wget -qO- --tries=3)
  else
    echo "✗ curl ou wget é necessário: sudo apt install curl" >&2; exit 1
  fi
  command -v tar >/dev/null 2>&1 || {
    echo "✗ tar é necessário." >&2; exit 1
  }

  local src="$ZOREN_HOME/src" url="https://codeload.github.com/${ZOREN_REPO}/tar.gz/${ZOREN_REF}"
  echo "→ Baixando Zoren Workstation (${ZOREN_REPO}@${ZOREN_REF})..."
  rm -rf "$src" && mkdir -p "$src"
  "${fetch[@]}" "$url" </dev/null | tar -xz --strip-components=1 -C "$src" ||
    {
      echo "✗ Falha ao baixar $url" >&2; exit 1
    }

  # Com `curl | bash` o stdin é o script; devolve o teclado ao instalador.
  if [[ -r /dev/tty ]]; then
    exec bash "$src/install.sh" "$@" </dev/tty
  fi
  exec bash "$src/install.sh" "$@"
}

# ---------------------------------------------------------------------------
# 2. Orquestrador
# ---------------------------------------------------------------------------
usage() {
  cat <<EOF
Zoren Workstation v$ZOREN_VERSION

Uso: install.sh [opções]

  -n, --dry-run            Mostra tudo que seria feito, sem executar nada
  -p, --profile <id>       Usa um perfil (veja --list-profiles) sem abrir o menu
  -m, --modules <a,b,c>    Instala módulos específicos (dependências entram sozinhas)
  -x, --exclude <a,b>      Remove módulos da seleção
  -y, --yes                Não pergunta nada (modo silencioso, para automação)
      --no-ui              Não usa Whiptail (perguntas em texto puro)
  -f, --force              Reinstala mesmo que o módulo já esteja instalado
  -v, --verbose            Mostra a saída dos comandos no console
  -l, --list               Lista os módulos disponíveis
      --list-profiles      Lista os perfis disponíveis
      --log-file <arquivo> Arquivo de log (padrão: ~/.zoren-workstation/logs/install.log)
  -V, --version            Mostra a versão
  -h, --help               Esta ajuda

Variáveis de ambiente úteis:
  ZOREN_REPO / ZOREN_REF   Repositório e branch/tag usados pelo bootstrap
  ZOREN_NODE_VERSION       Versão do Node (padrão ${ZOREN_NODE_VERSION:-26.15.0})
  ZOREN_PHP_VERSION        Versão do PHP instalada pelo php.new (padrão: 8.5)
  NO_COLOR=1               Desliga cores

Exemplos:
  install.sh --dry-run --profile laravel
  install.sh -y -m docker,node,zsh
EOF
}

list_modules() {
  local id
  printf '%-16s %-12s %s\n' "ID" "CATEGORIA" "DESCRIÇÃO"
  for id in $(modules_sorted); do
    printf '%-16s %-12s %s%s\n' "$id" "${MOD_CATEGORY[$id]}" "${MOD_DESC[$id]:-${MOD_LABEL[$id]}}" \
      "${MOD_DEPS[$id]:+  (requer: ${MOD_DEPS[$id]})}"
  done
}

list_profiles() {
  local id
  for id in "${PROFILE_IDS[@]}"; do
    printf '%-14s %s\n    %s\n' "$id" "${PROFILE_NAME[$id]}" "${PROFILE_MODULES[$id]}"
  done
}

# Interface: perfil → checklist → resolução de dependências → resumo.
# Preenche SELECTED (array). Retorna 1 se o usuário desistiu.
select_interactively() {
  local entries=() id profile chosen line

  while true; do
    entries=()
    for id in "${PROFILE_IDS[@]}"; do entries+=("$id|$(ui_pad "${PROFILE_NAME[$id]}" 15)${PROFILE_DESC[$id]}"); done
    entries+=("custom|$(ui_pad Personalizado 15)Escolher um a um")
    profile="$(ui_menu "Qual perfil deseja instalar?" "${entries[@]}")" || return 1
    [[ -n "$profile" ]] || return 1

    local preset=" "
    [[ "$profile" != custom ]] && preset=" ${PROFILE_MODULES[$profile]} "

    entries=()
    for id in $(modules_sorted); do
      local state=off
      [[ "$preset" == *" $id "* ]] && state=on
      local branch=""
      [[ -n "${MOD_PARENT[$id]:-}" ]] && branch="└ "
      entries+=("$id|$(ui_pad "${MOD_CATEGORY[$id]}" 12)$branch${MOD_LABEL[$id]}|$state")
    done

    chosen="$(ui_checklist "Selecione os componentes:" "${entries[@]}")" || continue
    SELECTED=()
    while IFS= read -r line; do [[ -n "$line" ]] && SELECTED+=("$line"); done <<<"$chosen"
    ((${#SELECTED[@]})) || {
      ui_msg "Nada selecionado."; continue
    }

    resolve_selection || continue
    confirm_summary && return 0
  done
}

# Expande dependências em PLAN (ordem de instalação) e avisa o que entrou sozinho.
resolve_selection() {
  local resolved added
  resolved="$(resolve_order "${SELECTED[@]}")" || return 1
  added="$(deps_added "$resolved" "${SELECTED[@]}" | grep -vx base || true)"
  PLAN=()
  while IFS= read -r id; do PLAN+=("$id"); done <<<"$resolved"
  if [[ -n "$added" ]]; then
    local names=""
    for id in $added; do names+="  • ${MOD_LABEL[$id]}\n"; done
    log_info "Dependências adicionadas automaticamente: $(echo "$added" | tr '\n' ' ')"
    ui_can_ask && ui_msg "$(printf 'Estes componentes são necessários e foram adicionados:\n\n%b' "$names")"
  fi
  return 0
}

# Uma linha por categoria, quebrando só entre nomes, para o resumo caber na tela.
confirm_summary() {
  local text="Resumo da Instalação\n\n" id cat label line
  local -a order=()
  local -A group=()
  for id in "${PLAN[@]}"; do
    [[ "${MOD_HIDDEN[$id]:-}" == 1 ]] && continue
    cat="${MOD_CATEGORY[$id]}"
    [[ -n "${group[$cat]:-}" ]] || order+=("$cat")
    group[$cat]+="${MOD_LABEL[$id]}"$'\n'
  done
  for cat in "${order[@]}"; do
    line=""
    while IFS= read -r label; do
      if [[ -n "$line" ]] && ((${#line} + ${#label} + 2 > 46)); then
        text+="$(ui_pad "$cat" 12)$line,\n"
        cat=""
        line=""
      fi
      line+="${line:+, }$label"
    done <<<"${group[$cat]%$'\n'}"
    text+="$(ui_pad "$cat" 12)$line\n"
  done
  is_dry && text+="\n(dry-run: nada será alterado)"
  text+="\nDeseja continuar?"
  ui_yesno "$(printf '%b' "$text")"
}

parse_args() {
  ARG_PROFILE=""
  ARG_MODULES=""
  ARG_EXCLUDE=""
  ACTION="install"
  while (($#)); do
    case "$1" in
      -n | --dry-run) DRY_RUN=1 ;;
      -p | --profile)
        ARG_PROFILE="${2:?--profile requer um valor}"; shift
        ;;
      -m | --modules)
        ARG_MODULES="${2:?--modules requer um valor}"; shift
        ;;
      -x | --exclude)
        ARG_EXCLUDE="${2:?--exclude requer um valor}"; shift
        ;;
      -y | --yes) ASSUME_YES=1 ;;
      --no-ui) NO_UI=1 ;;
      -f | --force) FORCE=1 ;;
      -v | --verbose) VERBOSE=1 ;;
      -l | --list) ACTION="list" ;;
      --list-profiles) ACTION="list-profiles" ;;
      --log-file)
        LOG_FILE="${2:?--log-file requer um valor}"; shift
        ;;
      -V | --version)
        echo "$ZOREN_VERSION"; exit 0
        ;;
      -h | --help) ACTION="help" ;;
      *)
        echo "Opção desconhecida: $1 (use --help)" >&2; exit 2
        ;;
    esac
    shift
  done
}

# Seleção não interativa (--profile / --modules).
select_from_args() {
  local id
  SELECTED=()
  if [[ -n "$ARG_PROFILE" ]]; then
    [[ -n "${PROFILE_MODULES[$ARG_PROFILE]+x}" ]] || die "Perfil desconhecido: $ARG_PROFILE (use --list-profiles)"
    # shellcheck disable=SC2206
    SELECTED+=(${PROFILE_MODULES[$ARG_PROFILE]})
  fi
  if [[ -n "$ARG_MODULES" ]]; then
    IFS=',' read -r -a _mods <<<"$ARG_MODULES"
    SELECTED+=("${_mods[@]}")
  fi
  if [[ -n "$ARG_EXCLUDE" ]]; then
    local -a keep=()
    IFS=',' read -r -a _ex <<<"$ARG_EXCLUDE"
    for id in "${SELECTED[@]}"; do
      [[ " ${_ex[*]} " == *" $id "* ]] || keep+=("$id")
    done
    SELECTED=("${keep[@]}")
  fi
}

main() {
  # Bootstrap: sem lib/ ao lado (curl|bash, process substitution) → baixa e reexecuta.
  local self="${BASH_SOURCE[0]:-}"
  if [[ -z "$self" || ! -f "$self" || ! -d "$(dirname "$self")/lib" ]]; then
    bootstrap "$@"
  fi

  ZOREN_ROOT="$(cd "$(dirname "$self")" && pwd)"
  DRY_RUN=0
  ASSUME_YES=0
  NO_UI=0
  FORCE=0
  VERBOSE=0
  export ZOREN_ROOT ZOREN_VERSION ZOREN_HOME

  # shellcheck disable=SC1091
  source "$ZOREN_ROOT/lib/logger.sh"
  for f in helpers system ui registry installer; do
    # shellcheck disable=SC1090
    source "$ZOREN_ROOT/lib/$f.sh"
  done
  # Configuração do usuário (ZOREN_NODE_VERSION etc.) — ponto de extensão p/ YAML/JSON.
  # shellcheck disable=SC1091
  [[ -r "$ZOREN_HOME/config.env" ]] && source "$ZOREN_HOME/config.env"

  parse_args "$@"
  modules_load
  profiles_load

  case "$ACTION" in
    help)
      usage; exit 0
      ;;
    list)
      list_modules; exit 0
      ;;
    list-profiles)
      list_profiles; exit 0
      ;;
  esac

  RUN_DIR="$(mktemp -d)"
  export RUN_DIR
  RUN_STARTED=$SECONDS
  trap 'rm -rf "$RUN_DIR"; [[ -n "${SUDO_KEEPALIVE_PID:-}" ]] && kill "$SUDO_KEEPALIVE_PID" 2>/dev/null; true' EXIT
  export PATH="$HOME/.local/bin:$HOME/.bun/bin:$HOME/.local/share/pnpm/bin:$HOME/.local/share/pnpm:$PATH"

  log_init
  detect_system
  ui_banner
  log_info "Sistema: $DISTRO_LABEL ($ARCH) · desktop: ${DESKTOP:-n/d} · log: $LOG_FILE"
  is_dry && log_warn "Modo --dry-run: nenhum comando será executado."

  system_is_supported || die "Distribuição não suportada ($OS_NAME). Suportadas: Ubuntu, Kubuntu, Linux Mint, Pop!_OS, Debian."
  if [[ "${EUID:-$(id -u)}" -eq 0 && "${ZOREN_ALLOW_ROOT:-0}" != 1 ]]; then
    die "Não execute como root: as configurações iriam para /root. Rode como seu usuário (o script usa sudo quando precisa)."
  fi

  # Seleção
  SELECTED=()
  PLAN=()
  if [[ -n "$ARG_PROFILE" || -n "$ARG_MODULES" ]]; then
    select_from_args
    ((${#SELECTED[@]})) || die "Nenhum módulo selecionado."
    resolve_selection || die "Falha ao resolver dependências."
  elif ui_can_ask; then
    # Whiptail é instalado antes do menu, se faltar.
    if ! command_exists whiptail && [[ "$NO_UI" != 1 ]]; then
      log_info "Instalando whiptail para a interface..."
      pkg_install whiptail || log_warn "Sem whiptail: usando interface em texto."
    fi
    select_interactively || {
      log_info "Instalação cancelada."; exit 0
    }
  else
    die "Modo não interativo: informe --profile ou --modules (veja --help)."
  fi

  # Garante o módulo base antes de tudo.
  if [[ " ${PLAN[*]} " != *" base "* ]]; then PLAN=(base "${PLAN[@]}"); fi

  if [[ -n "$ARG_PROFILE$ARG_MODULES" && "$ASSUME_YES" != 1 ]]; then
    confirm_summary || {
      log_info "Instalação cancelada."; exit 0
    }
  fi

  if ! is_dry; then
    log_info "Autenticando sudo (uma vez)..."
    sudo -v || die "sudo é necessário."
    # Saída descartada: o "sleep" sobrevive ao kill e seguraria o pipe de quem
    # captura a saída do instalador.
    (while true; do
      sleep 50
      sudo -n true 2>/dev/null || exit
    done) >/dev/null 2>&1 &
    SUDO_KEEPALIVE_PID=$!
  fi

  installer_run_all "${PLAN[@]}"
  local status=0
  installer_report || status=1
  offer_shell_reload
  return "$status"
}

# PATH, nvm e shell padrão novos só valem em um terminal novo. Como o script não
# altera o terminal de quem o chamou, oferece abrir um shell de login por cima.
offer_shell_reload() {
  is_dry && return 0
  ui_can_ask || return 0
  ui_yesno "$(printf 'A instalação terminou. Recarregar o terminal agora?\n\nOs programas passam a funcionar nesta janela.\n\nDepois, quando puder, saia da sessão e entre de novo (uma vez só)\npara usar o docker sem sudo. Não precisa rodar o instalador de novo.')" || return 0
  local shell
  shell="$(getent passwd "$(id -un)" | cut -d: -f7)"
  [[ -x "$shell" ]] || shell="${SHELL:-/bin/bash}"
  # exec não dispara o trap de saída: limpa aqui.
  rm -rf "$RUN_DIR"
  [[ -n "${SUDO_KEEPALIVE_PID:-}" ]] && kill "$SUDO_KEEPALIVE_PID" 2>/dev/null
  exec "$shell" -l </dev/tty
}

main "$@"
