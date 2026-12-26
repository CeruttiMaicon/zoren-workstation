#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo git — git + git-flow.

module_register git label="Git" category="Dev" deps="base" cmd="git" \
  desc="Git e git-flow"

install_git() {
  pkg_install git
  pkg_install_optional git-flow
}

validate_git() {
  git --version >/dev/null
}

# --- git-signing: commits assinados com a chave SSH do 1Password -----------
module_register git-signing label="Git: assinatura 1Password" category="Dev" \
  deps="git 1password-ssh" \
  desc="Assina commits/tags com a chave SSH do 1Password"

OP_SSH_SIGN="/opt/1Password/op-ssh-sign"
ALLOWED_SIGNERS="$HOME/.ssh/allowed_signers"

installed_git_signing() {
  [[ "$(git config --global --get commit.gpgsign 2>/dev/null)" == true ]] &&
    [[ "$(git config --global --get gpg.format 2>/dev/null)" == ssh ]] &&
    [[ -n "$(git config --global --get user.signingkey 2>/dev/null)" ]]
}

install_git_signing() {
  local name email key keys

  [[ -x "$OP_SSH_SIGN" ]] || is_dry || {
    log_error "$OP_SSH_SIGN não encontrado (instale o app desktop do 1Password)."
    return 1
  }

  name="$(git config --global user.name 2>/dev/null || true)"
  email="$(git config --global user.email 2>/dev/null || true)"
  [[ -n "$name" ]] || { name="${ZOREN_GIT_NAME:-$(ui_input 'Nome para o git' '')}"; }
  [[ -n "$email" ]] || { email="${ZOREN_GIT_EMAIL:-$(ui_input 'E-mail para o git' '')}"; }
  if [[ -z "$name" || -z "$email" ]]; then
    is_dry && {
      log_dry "git config user.name/user.email"
      name="<nome>"
      email="<email>"
    } || {
      log_error "Defina ZOREN_GIT_NAME e ZOREN_GIT_EMAIL (modo não interativo)."
      return 1
    }
  fi
  run git config --global user.name "$name"
  run git config --global user.email "$email"

  key="${ZOREN_GIT_SIGNING_KEY:-$(git config --global --get user.signingkey 2>/dev/null || true)}"
  if [[ -z "$key" ]] && ! is_dry; then
    keys="$(SSH_AUTH_SOCK="$HOME/.1password/agent.sock" ssh-add -L 2>/dev/null || true)"
    # Prefere ed25519; senão a primeira chave.
    key="$(printf '%s\n' "$keys" | awk '$1=="ssh-ed25519"{print $1" "$2; exit}')"
    [[ -n "$key" ]] || key="$(printf '%s\n' "$keys" | awk '/^ssh-/{print $1" "$2; exit}')"
    [[ -n "$key" ]] || {
      log_error "Nenhuma chave no agente do 1Password."; return 1
    }
  fi
  is_dry && key="${key:-<chave-do-1password>}"

  run git config --global gpg.format ssh
  run git config --global user.signingkey "$key"
  run git config --global gpg.ssh.program "$OP_SSH_SIGN"
  run git config --global commit.gpgsign true
  run git config --global tag.gpgsign true

  mkdir -p "$HOME/.ssh" 2>/dev/null || true
  if ! is_dry; then
    touch "$ALLOWED_SIGNERS"
    grep -qF "$email $key" "$ALLOWED_SIGNERS" || echo "$email $key" >>"$ALLOWED_SIGNERS"
  else
    log_dry "adicionar chave em $ALLOWED_SIGNERS"
  fi
  run git config --global gpg.ssh.allowedSignersFile "$ALLOWED_SIGNERS"

  add_note "Cadastre a chave no GitHub como \"Signing Key\" (Settings → SSH and GPG keys) e verifique o e-mail $email."
}

validate_git_signing() {
  # Commit de teste num repositório temporário (o 1Password pode pedir autorização).
  local tmp rc=0
  tmp="$(mktemp -d)"
  git -C "$tmp" init -q &&
    git -C "$tmp" commit -q --allow-empty -m "teste de assinatura" &&
    git -C "$tmp" verify-commit HEAD >/dev/null 2>&1 || rc=1
  rm -rf "$tmp"
  ((rc == 0)) || log_error "Falha ao assinar: o 1Password está aberto e desbloqueado?"
  return "$rc"
}
