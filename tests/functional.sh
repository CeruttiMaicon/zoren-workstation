#!/usr/bin/env bash
# Teste funcional: instala de verdade em um Ubuntu ou Debian limpo (container descartável)
# os módulos que não precisam de interface gráfica, e roda duas vezes para
# conferir que repetir não quebra nada.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${ZOREN_TEST_IMAGE:-ubuntu:latest}"
MODULES="${ZOREN_TEST_MODULES:-git,zsh,starship,eza,nvm,node,pnpm,bun}"
docker info >/dev/null 2>&1 || {
  echo "Docker não disponível." >&2; exit 1
}

docker run --rm -e MODULES="$MODULES" -v "$ROOT:/src:ro" "$IMAGE" bash -c '
  set -e
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq sudo ca-certificates curl >/dev/null
  useradd -m -s /bin/bash tester
  echo "tester ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/tester
  mkdir /home/tester/zw
  cp -r /src/install.sh /src/lib /src/modules /src/profiles /src/configs /home/tester/zw/
  chown -R tester: /home/tester/zw
  su - tester -c "
    set -e
    cd ~/zw
    for round in 1 2; do
      rc=0
      bash install.sh --yes --modules $MODULES >~/round\$round.log 2>&1 || rc=\$?
      # Resultado por módulo, lido pela matriz de compatibilidade.
      [ \$round = 2 ] && [ \$rc = 0 ] || grep -o \"RESUMO .*\" ~/.zoren-workstation/logs/install.log || true
      [ \$rc = 0 ] || { tail -30 ~/round\$round.log; exit 1; }
      ! grep -E \"^✗\" ~/round\$round.log
    done
    zsh -ic \"starship --version && eza --version && node --version && pnpm --version && bun --version\" >/dev/null
    test -e ~/.config/starship.toml
    grep -q zoren-workstation ~/.zshrc
  "
  echo "✓ instalação no container ok"
'
