#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos php e composer.
#
# O PHP vem do php.new (o instalador indicado pela documentação do Laravel), que
# instala PHP, Composer e o comando "laravel" em ~/.config/herd-lite, sem sudo.
# Outra versão: exporte ZOREN_PHP_VERSION=8.4.

PHP_NEW_HOME="$HOME/.config/herd-lite/bin"

# Deixa o PHP do php.new visível para os próximos passos desta instalação.
use_php_new() {
  [[ -x "$PHP_NEW_HOME/php" ]] || return 0
  [[ ":$PATH:" == *":$PHP_NEW_HOME:"* ]] || export PATH="$PHP_NEW_HOME:$PATH"
  export PHP_INI_SCAN_DIR="$PHP_NEW_HOME:${PHP_INI_SCAN_DIR:-}"
}
use_php_new

module_register php label="PHP" category="Dev" deps="base" cmd="php" \
  desc="PHP, Composer e o instalador do Laravel (php.new)"

install_php() {
  # O script do php.new chama "clear", que apagaria a saída do instalador (e o
  # derruba quando não há TERM), e exige a variável SHELL.
  run_sh "clear() { :; }; export -f clear; export SHELL=\"\${SHELL:-/bin/bash}\"; curl -fsSL https://php.new/install/linux/${ZOREN_PHP_VERSION:-8.5} | bash"
  shell_snippet php <<'EOF_SNIPPET'
if [ -d "$HOME/.config/herd-lite/bin" ]; then
  export PATH="$HOME/.config/herd-lite/bin:$PATH"
  export PHP_INI_SCAN_DIR="$HOME/.config/herd-lite/bin:${PHP_INI_SCAN_DIR:-}"
fi
EOF_SNIPPET
  use_php_new
}

validate_php() { php -v >/dev/null && php -m | grep -i mbstring >/dev/null; }

# --- composer --------------------------------------------------------------
module_register composer label="Composer" category="Dev" deps="php" cmd="composer" \
  desc="Gerenciador de dependências do PHP (instalador oficial, com checagem de hash)"

install_composer() {
  if is_dry; then
    log_dry "baixar composer-setup.php, validar SHA-384 e instalar em /usr/local/bin/composer"
    return 0
  fi
  local tmp expected actual
  tmp="$(mktemp -d "$RUN_DIR/composer.XXXXXX")"
  expected="$(curl -fsSL https://composer.github.io/installer.sig)"
  download https://getcomposer.org/installer "$tmp/composer-setup.php"
  actual="$(php -r "echo hash_file('sha384', '$tmp/composer-setup.php');")"
  if [[ -z "$expected" || "$expected" != "$actual" ]]; then
    log_error "Hash do instalador do Composer não confere — abortando por segurança."
    return 1
  fi
  run_sudo "$(command -v php)" "$tmp/composer-setup.php" --quiet --install-dir=/usr/local/bin --filename=composer
}

validate_composer() { composer --version >/dev/null; }
