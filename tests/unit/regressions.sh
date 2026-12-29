#!/usr/bin/env bash
# Regressões de ponta a ponta, sem dependências. Rodadas por tests/run.sh unit.
# Tudo roda com HOME temporário e --dry-run: nenhum teste altera a máquina.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export NO_COLOR=1
PASS=0
FAIL=0

ok() {
  PASS=$((PASS + 1))
  printf '  ✓ %s\n' "$1"
}
bad() {
  FAIL=$((FAIL + 1))
  printf '  ✗ %s\n' "$1"
}
check() { # check "descrição" comando...
  local desc=$1; shift
  if "$@" >/dev/null 2>&1; then ok "$desc"; else bad "$desc"; fi
}
zoren() { HOME="$TMP_HOME" "$ROOT/install.sh" "$@" 2>&1; }

TMP_HOME="$(mktemp -d)"
trap 'rm -rf "$TMP_HOME"' EXIT

echo "Contrato dos módulos (install_/validate_ para cada módulo registrado)"
out="$(HOME="$TMP_HOME" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); DRY_RUN=1; LOG_FILE=/dev/null; ZOREN_VERSION=test
  for f in logger helpers system ui registry installer; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load
  for id in "${MODULE_IDS[@]}"; do
    fn=$(module_fn "$id")
    declare -F "install_$fn"  >/dev/null || echo "FALTA install_$fn"
    declare -F "validate_$fn" >/dev/null || echo "FALTA validate_$fn"
    for d in ${MOD_DEPS[$id]}; do module_exists "$d" || echo "DEP INEXISTENTE $id -> $d"; done
  done
  # dependências sem ciclo
  resolve_order "${MODULE_IDS[@]}" >/dev/null || echo "CICLO/ERRO em resolve_order"
' 2>&1)"
if [[ -z "$out" ]]; then ok "todos os módulos cumprem o contrato"; else
  bad "contrato:"
  echo "$out" | sed 's/^/      /'
fi

echo "Perfis referenciam módulos existentes"
bad_profiles="$(HOME="$TMP_HOME" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load; profiles_load
  for p in "${PROFILE_IDS[@]}"; do for m in ${PROFILE_MODULES[$p]}; do module_exists "$m" || echo "$p -> $m"; done; done
' 2>&1)"
if [[ -z "$bad_profiles" ]]; then ok "perfis válidos"; else bad "perfis: $bad_profiles"; fi

echo "CLI"
check "--help" zoren --help
check "--version" zoren --version
check "--list" zoren --list
out="$(zoren --dry-run --profile laravel)"
rc=$?
[[ $rc -eq 0 ]] && ok "dry-run laravel termina com 0" || bad "dry-run laravel saiu com $rc"
grep -q "Resumo da Instalação" <<<"$out" && ok "relatório final impresso" || bad "sem relatório"
grep -q "Composer" <<<"$out" && ok "Composer incluído" || bad "Composer ausente"
out="$(zoren --dry-run --modules composer)"
grep -q "PHP" <<<"$out" && ok "dependência: composer puxa PHP" || bad "composer não puxou php"
out="$(zoren --dry-run --profile laravel --exclude docker,bun)"
grep -q "▶ Docker" <<<"$out" && bad "--exclude não removeu docker" || ok "--exclude remove módulos"
zoren --modules inexistente --dry-run >/dev/null
[[ $? -ne 0 ]] && ok "módulo inexistente falha" || bad "módulo inexistente passou"
[[ ! -e "$TMP_HOME/.bashrc" ]] && ok "dry-run não criou arquivos no HOME (rc)" || bad "dry-run alterou o HOME"

echo "Interface (whiptail dentro de \$(...), em um pseudo-terminal)"
if command -v script >/dev/null; then
  mkdir -p "$TMP_HOME/bin"
  # whiptail falso: como o real, devolve a resposta pelo stderr.
  printf '#!/bin/sh\necho escolhido-no-whiptail >&2\n' >"$TMP_HOME/bin/whiptail"
  chmod +x "$TMP_HOME/bin/whiptail"
  cat >"$TMP_HOME/ui-test.sh" <<EOF
source "$ROOT/lib/helpers.sh"; source "$ROOT/lib/ui.sh"
echo "menu=\$(ui_menu t 'a|A')"
echo "check=\$(ui_checklist t 'a|A|off')"
echo "input=\$(ui_input t padrao)"
EOF
  out="$(PATH="$TMP_HOME/bin:$PATH" timeout 20 script -qec "bash '$TMP_HOME/ui-test.sh'" /dev/null </dev/null)"
  for w in menu check input; do
    grep -q "$w=escolhido-no-whiptail" <<<"$out" && ok "$w usa whiptail" || bad "$w caiu no modo texto"
  done
else
  echo "  (script não instalado — pulado)"
fi

echo "pnpm e diagnóstico do agente SSH"
mkdir -p "$TMP_HOME/.local/share/pnpm/bin"
printf '#!/bin/sh\necho 11.0.0\n' >"$TMP_HOME/.local/share/pnpm/bin/pnpm"
chmod +x "$TMP_HOME/.local/share/pnpm/bin/pnpm"
out="$(HOME="$TMP_HOME" PATH=/usr/bin:/bin bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load
  validate_pnpm && echo pnpm-ok
  github_ssh_ok || echo "$OP_SSH_REASON"
' 2>&1)"
grep -q "pnpm-ok" <<<"$out" && ok "pnpm achado em PNPM_HOME/bin" || bad "pnpm não achado"
grep -q "O agente não está ativo" <<<"$out" && ok "falha do SSH explica o motivo" || bad "sem motivo da falha"

echo "Regressões do teste em VM (Ubuntu 26.10 em pt-BR)"
mkdir -p "$TMP_HOME/fake"
cat >"$TMP_HOME/fake/apt-cache" <<'EOF'
#!/bin/sh
[ "$LC_ALL" = C ] && echo "  Candidate: 1.0" || echo "  Candidato: 1.0"
EOF
# escreve de novo depois que o leitor já achou a linha, como o fc-list real
printf '#!/bin/sh\necho "Fira Code"; sleep 0.3; echo outra\n' >"$TMP_HOME/fake/fc-list"
printf '#!/bin/sh\necho "ssh-ed25519 AAAA chave"\n' >"$TMP_HOME/fake/ssh-add"
printf '#!/bin/sh\necho "Hi u! You have successfully authenticated." >&2; exit 1\n' >"$TMP_HOME/fake/ssh"
printf '#!/bin/sh\nprintf https://github.com/o/r/releases/tag/v1.2.3\n' >"$TMP_HOME/fake/curl"
chmod +x "$TMP_HOME"/fake/*
python3 -c 'import socket,sys; socket.socket(socket.AF_UNIX).bind(sys.argv[1])' "$TMP_HOME/agent.sock"
out="$(HOME="$TMP_HOME" LC_ALL='' PATH="$TMP_HOME/fake:/usr/bin:/bin" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load
  pkg_has_candidate x && echo candidato-ok
  validate_firacode && echo fonte-ok
  OP_AGENT_SOCK="$HOME/agent.sock"; github_ssh_ok && echo ssh-ok
  echo "versao=$(github_latest_version o/r)"
' 2>&1)"
for w in candidato-ok fonte-ok ssh-ok versao=1.2.3; do
  grep -q "$w" <<<"$out" && ok "$w" || bad "$w"
done

echo "Dock do GNOME"
mkdir -p "$TMP_HOME/apps"
touch "$TMP_HOME/apps/"{opendeck,org.gnome.Nautilus,code,1password}.desktop
out="$(HOME="$TMP_HOME" ZOREN_APP_DIRS="$TMP_HOME/apps" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load; dock_favorites
' 2>&1)"
[[ "$out" == "['opendeck.desktop', 'org.gnome.Nautilus.desktop', 'code.desktop', '1password.desktop']" ]] &&
  ok "fixa só o que existe, na ordem" || bad "atalhos: $out"

echo "Ordem de instalação"
out="$(zoren --dry-run --modules vscode-sync)"
[[ "$(grep -oE "▶ (Google Chrome|VS Code: Settings Sync)" <<<"$out" | head -1)" == "▶ Google Chrome" ]] &&
  ok "Chrome antes do login do VS Code" || bad "Chrome não veio antes do VS Code Sync"

out="$(zoren --dry-run --profile zoren-full)"
[[ "$(grep -oE "▶ (1Password: agente SSH|Google Chrome: login|VS Code: Settings Sync)" <<<"$out" | tr '\n' ' ')" == "▶ 1Password: agente SSH ▶ Google Chrome: login ▶ VS Code: Settings Sync " ]] &&
  ok "passos manuais na ordem" || bad "ordem dos passos manuais"
for a in 1password google-chrome code; do
  grep -q "abrir $a" <<<"$out" && ok "abre $a" || bad "não abre $a"
done

grep -A3 "abrir google-chrome" <<<"$out" | grep "Passo manual no Google Chrome" >/dev/null &&
  grep -q "Passo manual no GitHub" <<<"$out" && ok "GitHub depois do login no Chrome" || bad "sem passo do GitHub"

echo "Atalhos, autostart e OpenLogi"
out="$(HOME="$TMP_HOME" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load
  gvariant_append "@as []" /a/; echo
  q=$(printf "\047"); gvariant_append "[$q/x/$q]" /a/; echo
  openlogi() { printf "%s\n" "  slot 1 (keyboard, x)" "  serial=KBD1" "  slot 2 MX Master 3S (mouse, y)" "  ext=00 serial=ABC123 unit_id=0"; }
  openlogi_config_rendered "$(openlogi_mouse_serial)"
' 2>&1)"
grep -qxF "['/a/']" <<<"$out" && grep -qxF "['/x/', '/a/']" <<<"$out" &&
  ok "atalhos acrescentados sem apagar os existentes" || bad "lista de atalhos"
grep -qF "$TMP_HOME/.local/bin/flameshot-gui" <<<"$out" && ! grep -q "__HOME__" <<<"$out" &&
  ok "perfil do OpenLogi usa o HOME do usuário" || bad "caminho no perfil do OpenLogi"
grep -qF 'selected_device = "serial:abc123"' <<<"$out" && ! grep -q "__SERIAL__" <<<"$out" &&
  ok "perfil do OpenLogi usa o mouse desta máquina" || bad "número de série no perfil do OpenLogi"

echo "Logins e Ollama"
mkdir -p "$TMP_HOME/fake-ollama"
printf '#!/bin/sh\nexit 0\n' >"$TMP_HOME/fake-ollama/ollama"
chmod +x "$TMP_HOME/fake-ollama/ollama"
out="$(PATH="$TMP_HOME/fake-ollama:$PATH" zoren --dry-run --profile zoren-full)"
for a in spotify warp-terminal /opt/Orca/orca-ide discord; do
  [[ "$(grep -nE "abrir (google-chrome|$a)( |$)" <<<"$out" | head -1)" == *google-chrome* ]] && grep -q "abrir $a" <<<"$out" &&
    ok "abre $a depois do Chrome" || bad "login do $a"
done
[[ "$(grep -oE "ollama pull [^ ]+" <<<"$out")" == "ollama pull qwen3.5:27b" ]] &&
  ok "só o qwen3.5:27b no Zoren Full" || bad "modelos do Ollama no perfil"
[[ "$(grep "▶" <<<"$out" | tail -2 | tr '\n' ' ')" == "▶ Ollama ▶ Modelo qwen3.5:27b (17GB) " ]] &&
  ok "Ollama é a última instalação" || bad "Ollama não ficou por último"

out="$(zoren --dry-run --profile zoren-full)"
[[ "$(grep -oE "▶ Orca(: voz| IDE|: login)" <<<"$out" | tr '\n' ' ')" == "▶ Orca IDE ▶ Orca: voz ▶ Orca: login " ]] &&
  ok "voz ativada antes de abrir o Orca" || bad "ordem da voz do Orca"
out="$(PATH="$TMP_HOME/fake-ollama:$PATH" zoren --dry-run --modules ollama)"
! grep -qE "ollama pull|huggingface" <<<"$out" && ok "sem modelos marcados, só o Ollama" || bad "baixou modelo sem pedir"

out="$(zoren --dry-run --profile zoren-full)"
grep -q "bash .*zshmap-extras/workstation/setup.sh" <<<"$out" && ok "chama o setup pessoal dos extras" || bad "setup pessoal"

echo "Programas extras"
# Finge que nada está instalado: o resultado não pode depender desta máquina.
mkdir -p "$TMP_HOME/nada"
printf '#!/bin/sh\nexit 1\n' >"$TMP_HOME/nada/dpkg-query"
chmod +x "$TMP_HOME/nada/dpkg-query"
out="$(PATH="$TMP_HOME/nada:$PATH" zoren --dry-run --force --profile zoren-full)"
for w in "apt-get install -y btop" "obs-studio" "add-apt-repository -y ppa:obsproject/obs-studio" \
  "apt-get install -y vlc" "xdg-mime default vlc.desktop" "Insomnia.Core-"; do
  grep -qF -- "$w" <<<"$out" && ok "$w" || bad "faltou: $w"
done

echo "Starship antes do ZshMap"
P="$(mktemp -d "$TMP_HOME/star.XXXX")"
out="$(HOME="$P" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null; DRY_RUN=0
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load
  mkdir -p "$HOME/.config" "$HOME/Projects/zshmap-extras"
  cp "$ZOREN_ROOT/configs/starship.toml" "$STARSHIP_DEST"
  echo "# meu" >"$STARSHIP_EXTRAS_SRC"
  starship_use_extras >/dev/null; cat "$STARSHIP_DEST"
' 2>&1)"
[[ "$out" == *"# meu"* ]] && ok "extras substituem a configuração genérica" || bad "starship: $out"

out="$(zoren --dry-run --profile zoren-full)"
grep -q "bash .*zshmap-extras/workstation/projects.sh" <<<"$out" && ok "clona os projetos pelos extras" || bad "projetos dos extras"

out="$(zoren --dry-run --profile zoren-full)"
grep -q "bash .*workstation/start-projects.sh" <<<"$out" && ok "configura os projetos pelos extras" || bad "start dos projetos"

out="$(bash -c '
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load; modules_sorted | grep "^ollama" | head -5 | tr "\n" " "
')"
[[ "$out" == "ollama ollama-"* ]] && ok "Ollama vem antes dos modelos" || bad "ordem da IA: $out"

out="$(bash -c '
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load
  declare -A seen=(); prev=""
  for id in $(modules_sorted); do
    parent="${MOD_PARENT[$id]:-}"
    [[ "$id" == *-login || "$id" == vscode-sync ]] && [[ -z "$parent" ]] && echo "$id: login sem programa"
    if [[ -n "$parent" ]]; then
      # logo abaixo do programa, ou de um irmão
      [[ "$prev" == "$parent" || "${MOD_PARENT[$prev]:-}" == "$parent" ]] || echo "$id: longe de $parent"
      [[ " ${MOD_DEPS[$id]} " == *" $parent "* ]] || echo "$id: não depende de $parent"
    fi
    if [[ "$id" == *-login || "$id" == vscode-sync ]]; then
      for dep in ${MOD_DEPS[$id]}; do
        [[ -n "${seen[$dep]:-}" ]] || echo "$id: listado antes de $dep"
      done
    fi
    seen[$id]=1; prev=$id
  done
')"
[[ -z "$out" ]] && ok "logins como subitem, depois do programa" || bad "ordem dos logins: $out"

out="$(XDG_CURRENT_DESKTOP=ubuntu:GNOME zoren --dry-run --modules gnome-clock)"
grep -q "clock-show-seconds true" <<<"$out" && grep -q "clock-show-weekday true" <<<"$out" &&
  ok "relógio com dia e segundos" || bad "relógio do GNOME"

echo "Pacotes base por distribuição"
mkdir -p "$TMP_HOME/nada"
printf '#!/bin/sh\nexit 1\n' >"$TMP_HOME/nada/dpkg-query"
chmod +x "$TMP_HOME/nada/dpkg-query"
for d in ubuntu debian; do
  printf 'ID=%s\nNAME=%s\nVERSION_ID=1\nVERSION_CODENAME=x\n' "$d" "$d" >"$TMP_HOME/os-$d"
done
out="$(PATH="$TMP_HOME/nada:$PATH" ZOREN_OS_RELEASE="$TMP_HOME/os-debian" zoren --dry-run --force --modules git)"
grep -q "apt-get install -y .*gnupg" <<<"$out" && ! grep -q "software-properties-common" <<<"$out" &&
  ok "Debian sem o pacote de PPA" || bad "pacotes base no Debian"
out="$(PATH="$TMP_HOME/nada:$PATH" ZOREN_OS_RELEASE="$TMP_HOME/os-ubuntu" zoren --dry-run --force --modules git)"
grep -q "software-properties-common" <<<"$out" && ok "Ubuntu com o pacote de PPA" || bad "pacotes base no Ubuntu"

echo "Perguntas do dpkg sobre arquivos de configuração"
out="$(PATH="$TMP_HOME/nada:$PATH" zoren --dry-run --force --modules update,git)"
calls="$(grep -E "apt-get (install|full-upgrade|remove) " <<<"$out")"
if grep -qv -- "--force-confold" <<<"$calls"; then
  bad "apt-get sem --force-confold"
elif grep -q "apt-get full-upgrade -y .*--force-confold" <<<"$out"; then
  ok "o apt mantém a configuração atual sem perguntar"
else
  bad "atualização sem apt-get full-upgrade"
fi

echo "Falhas dos projetos"
printf 'ok\tsrp\t\nfalha\tcetti-back\tcontainers\n' >"$TMP_HOME/resultado.tsv"
out="$(HOME="$TMP_HOME" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE="$HOME/projetos.log"
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load
  report_project_failures "$HOME/resultado.tsv"
  cat "$LOG_FILE" "$RUN_DIR/notes"
' 2>&1)"
grep -q "cetti-back falhou em: containers" <<<"$out" && ! grep -q "Projeto srp" <<<"$out" &&
  ok "o log diz qual projeto falhou e onde" || bad "falhas dos projetos: $out"

echo "Começo da instalação e presets"
for profile in zoren-full essencial; do
  out="$(zoren --dry-run --profile "$profile")"
  [[ "$(grep "▶" <<<"$out" | head -8 | tr '\n' ' ')" == "▶ Pacotes base ▶ 1Password ▶ Git ▶ 1Password: agente SSH ▶ Google Chrome ▶ Google Chrome: login ▶ Spotify ▶ Spotify: login " ]] &&
    ok "1Password, navegador e Spotify primeiro no $profile" || bad "ordem do $profile"
done
out="$(bash -c '
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); LOG_FILE=/dev/null
  for f in logger helpers system ui registry; do source "$ZOREN_ROOT/lib/$f.sh"; done
  modules_load; resolve_order $(modules_sorted | head -6) | head -8 | tr "\n" " "
')"
[[ "$out" == "base 1password git 1password-ssh chrome chrome-login spotify spotify-login " ]] &&
  ok "o menu segue a mesma ordem" || bad "começo do menu: $out"
out="$(zoren --dry-run --profile projetos)"
grep -q "start-projects.sh" <<<"$out" && ! grep -qE "▶ (Spotify|Google Chrome)" <<<"$out" &&
  ok "preset Projetos só com o que os projetos precisam" || bad "preset Projetos"
out="$(PATH=/usr/bin:/bin zoren --dry-run --force --modules php)"
grep -q "php.new/install/linux/8.5" <<<"$out" && ok "PHP pelo php.new" || bad "PHP não usa o php.new"

echo "Isolamento de falhas"
out="$(HOME="$TMP_HOME" bash -c '
  set -uo pipefail
  ZOREN_ROOT="'"$ROOT"'"; RUN_DIR=$(mktemp -d); DRY_RUN=0; FORCE=0; LOG_FILE="$HOME/t.log"; ZOREN_VERSION=test; RUN_STARTED=$SECONDS
  for f in logger helpers system ui registry installer; do source "$ZOREN_ROOT/lib/$f.sh"; done
  module_register a label=A deps=""; module_register b label=B deps="a"; module_register c label=C deps=""
  install_a() { false; echo nao-deve-chegar-aqui; }; validate_a() { true; }
  install_b() { true; }; validate_b() { true; }
  install_c() { true; }; validate_c() { true; }
  log_init; installer_run_all a b c; installer_report
' 2>&1)"
grep -q "✗ A" <<<"$out" && ok "módulo A falhou" || bad "A deveria falhar"
grep -q "⊘ B" <<<"$out" && ok "B bloqueado pela dependência" || bad "B deveria ser bloqueado"
grep -q "✓ C" <<<"$out" && ok "C instalou apesar da falha de A" || bad "C deveria instalar"
grep -q "nao-deve-chegar-aqui" <<<"$out" && bad "set -e do módulo não funcionou" || ok "set -e interrompe só o módulo"

printf '\n%d ok, %d falhas\n' "$PASS" "$FAIL"
((FAIL == 0))
