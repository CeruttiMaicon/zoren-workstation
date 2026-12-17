#!/usr/bin/env bash
# shellcheck shell=bash
# Módulo vscode — Visual Studio Code pelo repositório oficial da Microsoft.

module_register vscode label="VS Code" category="Editores" deps="base" cmd="code" \
  desc="Visual Studio Code (repositório oficial)"

install_vscode() {
  pkg_add_repo vscode "https://packages.microsoft.com/keys/microsoft.asc" \
    "deb [arch=amd64,arm64,armhf signed-by=@KEYRING@] https://packages.microsoft.com/repos/code stable main"
  pkg_install code
}

validate_vscode() { code --version >/dev/null; }
