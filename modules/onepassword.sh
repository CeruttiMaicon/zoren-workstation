#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos 1Password: app + CLI, e o agente SSH (com verificação real no GitHub).

module_register 1password label="1Password" category="Segurança" deps="base" cmd="1password" \
  desc="App desktop + 1Password CLI (op)"

install_1password() {
  local arch="$ARCH"
  [[ "$arch" == amd64 || "$arch" == arm64 ]] || { log_error "Arquitetura $arch não suportada pelo 1Password."; return 1; }

  pkg_add_repo 1password "https://downloads.1password.com/linux/keys/1password.asc" \
    "deb [arch=${arch} signed-by=@KEYRING@] https://downloads.1password.com/linux/debian/${arch} stable main"

  # Política debsig (verificação de assinatura do .deb), conforme a doc oficial.
  run_sudo mkdir -p /etc/debsig/policies/AC2D62742012EA22 /usr/share/debsig/keyrings/AC2D62742012EA22
  run_sh "curl -fsSL https://downloads.1password.com/linux/debian/debsig/1password.pol | $SUDO tee /etc/debsig/policies/AC2D62742012EA22/1password.pol >/dev/null"
  run_sh "curl -fsSL https://downloads.1password.com/linux/keys/1password.asc | $SUDO gpg --dearmor --yes -o /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg"

  pkg_install 1password 1password-cli
}

validate_1password() {
  command_exists 1password && command_exists op && op --version >/dev/null
}

# --- 1password-ssh ---------------------------------------------------------
module_register 1password-ssh label="1Password: agente SSH" category="Segurança" \
  deps="1password git" \
  desc="Configura o agente SSH do 1Password e valida o acesso ao GitHub"

OP_AGENT_SOCK="$HOME/.1password/agent.sock"
SSH_CONFIG="$HOME/.ssh/config"
SSH_MATCH_LINE='Match exec "test -z \"$SSH_CONNECTION\""'

# O agente responde e o GitHub nos reconhece?
github_ssh_ok() {
  [[ -S "$OP_AGENT_SOCK" ]] || return 1
  SSH_AUTH_SOCK="$OP_AGENT_SOCK" ssh-add -L 2>/dev/null | grep -q '^ssh-' || return 1
  SSH_AUTH_SOCK="$OP_AGENT_SOCK" ssh -o BatchMode=yes -o ConnectTimeout=10 \
    -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 | grep -q 'successfully authenticated'
}

installed_1password_ssh() { github_ssh_ok; }

install_1password_ssh() {
  # ~/.ssh/config: usa o agente do 1Password, exceto dentro de sessões SSH
  # (onde vale o agente encaminhado com ssh -A).
  if ! is_dry; then
    mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"
    if ! grep -qxF "$SSH_MATCH_LINE" "$SSH_CONFIG" 2>/dev/null; then
      printf '%s\n\tIdentityAgent ~/.1password/agent.sock\n' "$SSH_MATCH_LINE" >>"$SSH_CONFIG"
      chmod 600 "$SSH_CONFIG"
    fi
  else
    log_dry "garantir IdentityAgent do 1Password em $SSH_CONFIG"
  fi

  ui_pause "Passo manual no 1Password:

  1. Abra o 1Password e faça login.
  2. Settings → Developer → marque \"Use the SSH agent\".
  3. Mantenha o app desbloqueado.

Depois clique em OK para validar o acesso ao GitHub."

  local tries=0
  until github_ssh_ok; do
    tries=$((tries + 1))
    is_dry && return 0
    if (( tries >= 3 )) || ! ui_can_ask || ! ui_yesno "Ainda não consegui autenticar no GitHub via 1Password.\n\nTentar novamente?"; then
      log_error "Agente SSH do 1Password não autenticou no GitHub (socket: $OP_AGENT_SOCK)."
      return 1
    fi
  done
}

validate_1password_ssh() { github_ssh_ok; }
