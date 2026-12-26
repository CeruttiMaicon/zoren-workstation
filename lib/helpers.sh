#!/usr/bin/env bash
# shellcheck shell=bash
# lib/helpers.sh — funções reutilizáveis pelos módulos.
#
# REGRA DE OURO: todo efeito colateral (instalar, escrever arquivo, mudar
# config) passa por `run`, `run_sh`, `run_sudo`, `write_*` ou `shell_snippet`.
# É isso que faz o --dry-run funcionar para QUALQUER módulo, inclusive os
# novos, sem que o autor precise pensar nele.

# `sudo` só quando não somos root.
if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then SUDO=""; else SUDO="sudo"; fi

command_exists() { command -v "$1" >/dev/null 2>&1; }

# Como command_exists, mas também enxerga os diretórios de binários que os
# instaladores de usuário usam (e que o PATH desta sessão ainda não tem).
bin_exists() {
  command_exists "$1" && return 0
  local d
  for d in "$HOME/.local/bin" "$HOME/.bun/bin" "$HOME/.local/share/pnpm/bin" "$HOME/.local/share/pnpm" "$HOME/.cargo/bin" "$HOME/.opencode/bin"; do
    [[ -x "$d/$1" ]] && return 0
  done
  return 1
}

is_dry() { [[ "${DRY_RUN:-0}" == 1 ]]; }

# ---------------------------------------------------------------------------
# Execução de comandos
# ---------------------------------------------------------------------------

# run <comando> [args...] — executa (ou só mostra, em --dry-run).
# A saída vai para o log; com --verbose também para o console.
run() {
  if is_dry; then
    log_dry "$*"; return 0
  fi
  log_cmd "$*"
  if [[ "${VERBOSE:-0}" == 1 ]]; then
    "$@" 2>&1 | tee -a "$LOG_FILE"
    return "${PIPESTATUS[0]}"
  fi
  "$@" >>"$LOG_FILE" 2>&1
}

# run_sh "<pipeline>" — para pipes/redirecionamentos (usa pipefail).
run_sh() { run bash -o pipefail -c "$1"; }

# run_sudo <comando> ... — igual a run, com sudo quando necessário.
run_sudo() {
  if [[ -n "$SUDO" ]]; then run sudo "$@"; else run "$@"; fi
}

# Executa até N vezes (rede instável). retry <n> <comando...>
retry() {
  local n=$1 i; shift
  for ((i = 1; i <= n; i++)); do
    "$@" && return 0
    log_warn "Tentativa $i/$n falhou: $*"
    sleep $((i * 2))
  done
  return 1
}

# ---------------------------------------------------------------------------
# Arquivos
# ---------------------------------------------------------------------------

# Escreve stdin em <arquivo> como root.   echo x | write_root_file /etc/foo
write_root_file() {
  if is_dry; then
    cat >/dev/null
    log_dry "escrever (root) $1"; return 0
  fi
  log_cmd "escrever (root) $1"
  run_sudo tee "$1" >/dev/null
}

# Escreve stdin em <arquivo> como usuário (cria diretórios).
write_user_file() {
  if is_dry; then
    cat >/dev/null
    log_dry "escrever $1"; return 0
  fi
  log_cmd "escrever $1"
  mkdir -p "$(dirname "$1")" && cat >"$1"
}

ensure_dir() { run mkdir -p "$@"; }

# Baixa uma URL para um arquivo. download <url> <destino>
download() {
  run retry 3 curl -fsSL --connect-timeout 20 -o "$2" "$1"
}

# Baixa um .deb, confere se é mesmo um .deb e instala.
#   install_deb_from_url <url> [nome-do-arquivo]
install_deb_from_url() {
  local url=$1 name=${2:-package.deb} tmp
  if is_dry; then
    log_dry "baixar $url"
    log_dry "apt-get install -y ./$name"
    return 0
  fi
  tmp="$(mktemp -d "$RUN_DIR/deb.XXXXXX")"
  download "$url" "$tmp/$name" || return 1
  # Páginas de erro HTML costumam chegar com status 200: valide o formato.
  if ! dpkg-deb --info "$tmp/$name" >/dev/null 2>&1; then
    log_error "O arquivo baixado de $url não é um .deb válido."
    return 1
  fi
  pkg_install_deb "$tmp/$name"
}

# ---------------------------------------------------------------------------
# GitHub Releases
# ---------------------------------------------------------------------------
# Lê o redirecionamento de /releases/latest em vez de usar a API, que sem
# autenticação aceita só 60 requisições por hora por IP.
#   github_latest_version <dono/repo>   → versão sem o "v" (vazio se falhar)
github_latest_version() {
  local url
  url="$(curl -fsS --connect-timeout 15 -o /dev/null -w '%{redirect_url}' \
    "https://github.com/$1/releases/latest" 2>/dev/null)" || return 0
  [[ "$url" == */releases/tag/* ]] && printf '%s\n' "${url##*/tag/}" | sed 's/^v//'
  return 0
}

# Clona o repositório ou faz pull se já existir. Tenta cada URL na ordem.
#   git_clone_or_update <destino> <url> [<url-fallback>...]
git_clone_or_update() {
  local dest=$1; shift
  if [[ -d "$dest/.git" ]]; then
    run git -C "$dest" pull --ff-only
    return
  fi
  local url
  for url in "$@"; do
    run git clone "$url" "$dest" && return 0
    log_warn "Falha ao clonar via $url"
  done
  return 1
}

# ---------------------------------------------------------------------------
# Integração com o shell (bash/zsh)
# ---------------------------------------------------------------------------
# Cada módulo grava um snippet em ~/.zoren-workstation/shell.d/<nome>.sh e um
# único bloco no ~/.bashrc/~/.zshrc faz `source` de todos. Assim nenhum módulo
# edita rc files diretamente, o oh-my-zsh pode reescrever o .zshrc sem perder
# nada, e no futuro basta apontar esse diretório para os seus dotfiles.

SHELL_D="$HOME/.zoren-workstation/shell.d"

shell_hook_install() {
  local rc block
  block='# >>> zoren-workstation >>>
for f in "$HOME"/.zoren-workstation/shell.d/*.sh; do [ -r "$f" ] && . "$f"; done
unset f
# <<< zoren-workstation <<<'
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    # .zshrc só se zsh existir/for usado; .bashrc sempre.
    [[ "$rc" == */.zshrc && ! -e "$rc" ]] && ! command_exists zsh && continue
    if is_dry; then
      log_dry "garantir bloco zoren-workstation em $rc"; continue
    fi
    touch "$rc"
    grep -qF '# >>> zoren-workstation >>>' "$rc" || printf '\n%s\n' "$block" >>"$rc"
  done
}

# shell_snippet <nome> < conteúdo
shell_snippet() {
  write_user_file "$SHELL_D/$1.sh"
  shell_hook_install
}

# ---------------------------------------------------------------------------
# JSON (jq)
# ---------------------------------------------------------------------------

# Mescla um objeto em um JSON (cria o arquivo se não existir).
#   json_merge <arquivo> '<json-objeto>'
json_merge() {
  local file=$1 patch=$2 tmp
  if is_dry; then
    log_dry "mesclar $patch em $file"; return 0
  fi
  mkdir -p "$(dirname "$file")"
  [[ -s "$file" ]] || echo '{}' >"$file"
  tmp="$(mktemp)"
  # settings.json do VS Code aceita comentários: se o jq não parsear, não mexe.
  if jq --argjson p "$patch" '. * $p' "$file" >"$tmp" 2>/dev/null; then
    mv "$tmp" "$file"
  else
    rm -f "$tmp"
    log_warn "$file não é JSON puro (comentários?) — configure à mão: $patch"
  fi
}

# ---------------------------------------------------------------------------
# Notas finais e interação com o usuário
# ---------------------------------------------------------------------------

# Registra uma pendência manual para o relatório final.
# (arquivo, não array: módulos rodam em subshells)
# Abre um programa gráfico solto do instalador, para um passo manual.
#   open_app <comando> [args...]
open_app() {
  if is_dry; then
    log_dry "abrir $1"; return 0
  fi
  ui_can_ask || return 0
  setsid -f "$@" >/dev/null 2>&1 </dev/null || log_warn "Abra o $1 manualmente."
}

add_note() { printf '%s\n' "$1" >>"$RUN_DIR/notes"; }
