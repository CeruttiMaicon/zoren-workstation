# Só roda dentro do container de tests/docker/run-tests.sh.
[[ -f /.dockerenv && "$(id -un)" == tester ]] || {
  echo "Testes de integração só rodam no container: tests/docker/run-tests.sh" >&2
  exit 1
}

# O PHP do php.new fica no HOME. Os testes o enxergam como um terminal novo, mas o
# instalador roda sem isso, como na primeira execução de verdade.
CLEAN_PATH="${PATH//"$HOME/.config/herd-lite/bin:"/}"
export PATH="$HOME/.config/herd-lite/bin:$PATH"
export PHP_INI_SCAN_DIR="$HOME/.config/herd-lite/bin:"

# Instala pelo caminho real do projeto.
zoren() { env -u PHP_INI_SCAN_DIR PATH="$CLEAN_PATH" bash "$HOME/zw/install.sh" -y "$@" 2>&1; }

# Fotografia do que uma segunda execução não pode mudar.
state() {
  dpkg-query -W -f='${Package} ${Version}\n'
  sudo find /etc/apt/sources.list.d /etc/apt/keyrings /usr/share/keyrings -type f -exec sha256sum {} + 2>/dev/null | sort -k2 || true
  sha256sum "$HOME/.bashrc" "$HOME"/.zoren-workstation/shell.d/*.sh 2>/dev/null || true
  find "$HOME" -maxdepth 2 ! -path "$HOME/zw*" ! -path "$HOME/.zoren-workstation/*" ! -path "$HOME/.cache*" \
    -printf '%p %m %u\n' | sort
  id -nG tester
  systemctl list-unit-files --state=enabled --no-legend 2>/dev/null | sort || true
}

# Reinstala com --force (executa o instalador de novo) e compara o estado.
assert_idempotent() {
  state >"$BATS_FILE_TMPDIR/antes"
  run zoren --force --modules "$1"
  echo "$output" | tail -30
  [ "$status" -eq 0 ]
  state >"$BATS_FILE_TMPDIR/depois"
  diff "$BATS_FILE_TMPDIR/antes" "$BATS_FILE_TMPDIR/depois"
}
