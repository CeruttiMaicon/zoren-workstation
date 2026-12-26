#!/usr/bin/env bash
# shellcheck shell=bash
# Módulos php e composer.
#
# Por padrão usa o PHP da própria distro. Para uma versão específica
# (ex.: 8.4) exporte ZOREN_PHP_VERSION=8.4 — o PPA ondrej/php é usado (Ubuntu).

module_register php label="PHP" category="Dev" deps="base" cmd="php" \
  desc="PHP CLI + extensões comuns de Laravel"

PHP_EXTENSIONS=(cli common mbstring xml curl zip bcmath gd intl mysql pgsql sqlite3)

install_php() {
  local prefix="php" p pkgs=()
  if [[ -n "${ZOREN_PHP_VERSION:-}" ]]; then
    [[ "$DISTRO_BASE" == ubuntu ]] || {
      log_error "ZOREN_PHP_VERSION só é suportado em base Ubuntu."; return 1
    }
    run_sudo add-apt-repository -y ppa:ondrej/php
    pkg_update force
    prefix="php${ZOREN_PHP_VERSION}"
  fi
  for p in "${PHP_EXTENSIONS[@]}"; do pkgs+=("${prefix}-${p}"); done
  pkg_install "${pkgs[@]}"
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
  run_sudo php "$tmp/composer-setup.php" --quiet --install-dir=/usr/local/bin --filename=composer
}

validate_composer() { composer --version >/dev/null; }
