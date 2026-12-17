#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo zshmap — clona zsh-map e zshmap-extras em ~/Projects e prepara o ~/.zshmap.yml.
# Os repositórios são clonados via SSH (agente do 1Password); se falhar, tenta HTTPS.

module_register zshmap label="ZshMap + extras" category="Shell" deps="git zsh 1password-ssh" \
  desc="Clona zsh-map e zshmap-extras em ~/Projects e cria ~/.zshmap.yml"

PROJECTS_DIR="${ZOREN_PROJECTS_DIR:-$HOME/Projects}"
ZSHMAP_OWNER="${ZOREN_ZSHMAP_OWNER:-CeruttiMaicon}"

installed_zshmap() {
  [[ -d "$PROJECTS_DIR/zsh-map/.git" && -d "$PROJECTS_DIR/zshmap-extras/.git" && -f "$HOME/.zshmap.yml" ]]
}

install_zshmap() {
  ensure_dir "$PROJECTS_DIR"

  # O zsh-map usa o `yq` do apt (python-yq) e o whiptail.
  pkg_install whiptail dialog yq

  local repo
  for repo in zsh-map zshmap-extras; do
    git_clone_or_update "$PROJECTS_DIR/$repo" \
      "git@github.com:${ZSHMAP_OWNER}/${repo}.git" \
      "https://github.com/${ZSHMAP_OWNER}/${repo}.git"
  done

  # Não sobrescreve configuração existente.
  if [[ ! -f "$HOME/.zshmap.yml" ]]; then
    run cp "$ZOREN_ROOT/configs/zshmap.yml" "$HOME/.zshmap.yml"
  fi

  add_note "ZshMap: abra \`$PROJECTS_DIR/zsh-map/zsh-map.sh\`, escolha \"Gerar .zprofile-auto\" e reabra o terminal."
}

validate_zshmap() {
  [[ -x "$PROJECTS_DIR/zsh-map/zsh-map.sh" || -f "$PROJECTS_DIR/zsh-map/zsh-map.sh" ]] &&
    [[ -d "$PROJECTS_DIR/zshmap-extras" ]] && [[ -f "$HOME/.zshmap.yml" ]]
}
