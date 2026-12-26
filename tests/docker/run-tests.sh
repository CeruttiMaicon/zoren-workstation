#!/usr/bin/env bash
# Roda cada tests/integration/*.bats em um container novo, descartado no fim.
# Só o docker.bats usa container privilegiado com systemd.
#   tests/docker/run-tests.sh              todos
#   tests/docker/run-tests.sh node docker  só esses
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BASE="${ZOREN_TEST_BASE:-ubuntu:24.04}"
IMAGE="zoren-test:${BASE//[:\/]/-}"
docker info >/dev/null 2>&1 || {
  echo "Docker não disponível." >&2
  exit 1
}
bash "$ROOT/tests/bootstrap.sh" bats || exit 1
BATS_VERSION="$(sed -n 's/^BATS_VERSION=//p' "$ROOT/tests/bootstrap.sh")"
BATS_DIR="${ZOREN_TOOLS_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/zoren-workstation-tests}/bats-$BATS_VERSION"

docker build -q --build-arg "BASE=$BASE" -t "$IMAGE" -f "$ROOT/tests/docker/Dockerfile.ubuntu" "$ROOT/tests/docker" >/dev/null ||
  exit 1

container=""
cleanup() {
  [[ -z "$container" ]] || docker rm -fv "$container" >/dev/null 2>&1
  container=""
}
trap cleanup EXIT

if (($# == 0)); then
  for file in "$ROOT"/tests/integration/*.bats; do
    file="${file##*/}"
    set -- "$@" "${file%.bats}"
  done
fi
failed=()
for name in "$@"; do
  printf '\n▶ %s (%s)\n' "$name" "$BASE"
  args=(-d -v "$ROOT:/src:ro" -v "$BATS_DIR:/opt/bats:ro")
  if [[ "$name" == docker ]]; then
    # /var/lib/docker e containerd em volumes: overlay sobre overlay não funciona.
    container="$(docker run "${args[@]}" --privileged --cgroupns=private --tmpfs /run --tmpfs /run/lock \
      -v /var/lib/docker -v /var/lib/containerd "$IMAGE" /sbin/init)" || exit 1
    # O boot limpa /tmp: só começa depois dele. "degraded" também serve.
    booted=0
    for _ in {1..90}; do
      state="$(docker exec "$container" systemctl is-system-running 2>/dev/null)"
      [[ "$state" == running || "$state" == degraded ]] && booted=1 && break
      sleep 1
    done
    ((booted)) || {
      echo "systemd não subiu no container (estado: ${state:-desconhecido})." >&2
      failed+=("$name")
      cleanup
      continue
    }
  else
    container="$(docker run "${args[@]}" "$IMAGE" sleep infinity)" || exit 1
  fi
  docker exec "$container" bash -c 'mkdir /home/tester/zw &&
    cp -r /src/install.sh /src/lib /src/modules /src/profiles /src/configs /src/tests /home/tester/zw/ &&
    chown -R tester: /home/tester/zw' || exit 1
  docker exec -u tester -w /home/tester/zw -e HOME=/home/tester -e USER=tester -e NO_COLOR=1 "$container" \
    /opt/bats/bin/bats --timing "tests/integration/$name.bats" || failed+=("$name")
  cleanup
done

((${#failed[@]} == 0)) || {
  echo "Integração falhou: ${failed[*]}" >&2
  exit 1
}
