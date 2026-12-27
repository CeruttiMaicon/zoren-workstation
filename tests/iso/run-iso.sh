#!/usr/bin/env bash
# Matriz de compatibilidade a partir da ISO oficial de desktop: baixa, confere o
# hash e usa o sistema de arquivos de dentro dela em um container com systemd.
#   tests/iso/run-iso.sh kubuntu-lts | kubuntu | zorin | pop
# Precisa de sudo, docker, xorriso, distro-info e uns 25 GB livres.
# Não passa pelo assistente de instalação da distro e não tem tela.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=tests/report.sh
source "$ROOT/tests/report.sh"

id="${1:-}"
fetch() { curl -fsSL --retry 3 "$@"; }
extra=""
case $id in
  kubuntu-lts | kubuntu)
    flag=--stable
    [[ $id == kubuntu-lts ]] && flag=--lts
    release="$(ubuntu-distro-info "$flag" -r)"
    release="${release%% *}"
    base="https://cdimage.ubuntu.com/kubuntu/releases/$release/release"
    read -r sha file < <(fetch "$base/SHA256SUMS" | grep 'desktop-amd64\.iso$' | tr -d '*' | sort -k2 -V | tail -1)
    url="$base/$file" name=Kubuntu extra=",fonts,kde"
    ;;
  zorin)
    mirror="https://mirrors.edge.kernel.org/zorinos-isos"
    major="$(fetch "$mirror/" | grep -oE 'href="[0-9]+/"' | grep -oE '[0-9]+' | sort -n | tail -1)"
    read -r sha file < <(fetch "$mirror/$major/SHA256SUMS.txt" | tr -d '*\r' |
      grep -E 'Zorin-OS-[0-9.]+-Core-64-bit(-r[0-9]+)?\.iso$' | sort -k2 -V | tail -1)
    url="$mirror/$major/$file" name="Zorin OS"
    ;;
  pop)
    release="$(ubuntu-distro-info --lts -r)"
    info="$(fetch "https://api.pop-os.org/builds/${release%% *}/generic")"
    url="$(jq -r .url <<<"$info")"
    sha="$(jq -r .sha_sum <<<"$info")"
    name="Pop!_OS"
    ;;
  *)
    echo "Uso: tests/iso/run-iso.sh kubuntu-lts|kubuntu|zorin|pop" >&2
    exit 2
    ;;
esac

work="$(mktemp -d "${ZOREN_ISO_DIR:-${TMPDIR:-/tmp}}/zoren-iso.XXXXXX")"
image="zoren-iso-$id"
container=""
mounts=()
cleanup() {
  [[ -z "$container" ]] || docker rm -fv "$container" >/dev/null 2>&1 || true
  local i
  for ((i = ${#mounts[@]} - 1; i >= 0; i--)); do sudo umount "${mounts[i]}" || true; done
  sudo rm -rf "$work"
}
trap cleanup EXIT
mount_on() { # mount_on <destino> <argumentos do mount...>
  local target=$1
  shift
  mkdir -p "$target"
  sudo mount "$@" "$target"
  mounts+=("$target")
}

echo "▶ $name: baixando $url"
fetch -o "$work/os.iso" "$url"
echo "$sha  $work/os.iso" | sha256sum -c -

mount_on "$work/iso" -o loop,ro "$work/os.iso"
echo "Conteúdo de casper/:"
ls "$work"/iso/casper*
# Uma imagem só, ou camadas que se sobrepõem (base, depois a completa).
layers=()
for dir in "$work"/iso/casper*; do
  if [[ -f "$dir/filesystem.squashfs" ]]; then
    layers=("$dir/filesystem.squashfs")
  elif [[ -f "$dir/minimal.squashfs" ]]; then
    layers=("$dir/minimal.squashfs")
    [[ -f "$dir/minimal.standard.squashfs" ]] && layers+=("$dir/minimal.standard.squashfs")
  fi
  ((${#layers[@]})) && break
done
((${#layers[@]})) || {
  echo "Não reconheci o sistema de arquivos desta ISO." >&2
  exit 1
}

lower=""
for i in "${!layers[@]}"; do
  mount_on "$work/layer$i" -t squashfs -o loop,ro "${layers[i]}"
  lower="$work/layer$i${lower:+:$lower}"
done
root="$work/layer0"
if ((${#layers[@]} > 1)); then
  mount_on "$work/merged" -t overlay overlay -o "lowerdir=$lower"
  root="$work/merged"
fi

echo "▶ Importando o sistema para o Docker"
sudo tar -C "$root" --numeric-owner -cf - . | docker import - "$image-raw" >/dev/null
for ((i = ${#mounts[@]} - 1; i >= 0; i--)); do sudo umount "${mounts[i]}"; done
mounts=()
rm "$work/os.iso"

# Mesma preparação dos containers de integração (usuário, systemd, unidades que
# mexeriam no computador). A rede e a tela ficam por conta do Docker.
docker build -q -t "$image" --build-arg "BASE=$image-raw" -f - "$ROOT/tests/docker" <<DOCKERFILE >/dev/null
$(sed -n '1,/^FROM/p' "$ROOT/tests/docker/Dockerfile.apt")
RUN sed -i '/^deb cdrom:/d' /etc/apt/sources.list 2>/dev/null || true; rm -f /etc/apt/sources.list.d/*cdrom*; id tester 2>/dev/null || true
$(sed -n '/^FROM/,$p' "$ROOT/tests/docker/Dockerfile.apt" | tail -n +2)
# Sem o udevd (mascarado acima), recarregar regras falha e deixa quebrados os
# pacotes que fazem isso ao instalar. No teste, esses dois comandos não fazem nada.
RUN dpkg-divert --rename --divert /usr/bin/udevadm.real /usr/bin/udevadm && \\
    printf '%s\\n' '#!/bin/sh' 'case \$1 in control | trigger) exit 0 ;; esac' \\
      'exec /usr/bin/udevadm.real "\$@"' >/usr/bin/udevadm && chmod +x /usr/bin/udevadm
# Nas ISOs de desktop parte destas unidades já é um atalho em /etc, e o
# "systemctl mask" se recusa a sobrescrever.
RUN for unit in display-manager.service gdm.service sddm.service cosmic-greeter.service \\
      NetworkManager.service systemd-networkd.service systemd-resolved.service snapd.service \\
      snapd.socket apt-daily.timer apt-daily-upgrade.timer; do \\
      ln -sfn /dev/null "/etc/systemd/system/\$unit"; done && \\
    ln -sfn /lib/systemd/system/multi-user.target /etc/systemd/system/default.target
DOCKERFILE

container="$(docker run -d --privileged --cgroupns=private --tmpfs /run --tmpfs /run/lock \
  -v /var/lib/docker -v /var/lib/containerd "$image" /sbin/init)"
state=""
for _ in {1..120}; do
  state="$(docker exec "$container" systemctl is-system-running 2>/dev/null || true)"
  [[ $state == running || $state == degraded ]] && break
  sleep 2
done
[[ $state == running || $state == degraded ]] || {
  docker logs "$container" | tail -30 >&2
  echo "systemd não subiu (estado: ${state:-desconhecido})." >&2
  exit 1
}

# shellcheck disable=SC2016
info="$(docker exec "$container" sh -c '. /etc/os-release; echo "$VERSION_ID|$(dpkg --print-architecture)"')"
IFS='|' read -r version arch <<<"$info"
row=("$name" "$version" "$arch" iso)

docker exec "$container" mkdir /home/tester/zw
tar -C "$ROOT" -cf - install.sh lib modules profiles configs | docker exec -i "$container" tar -C /home/tester/zw -xf -
docker exec "$container" chown -R tester: /home/tester/zw
# A distro define a sessão: é por ela que os módulos reconhecem o KDE.
desktop=GNOME
[[ $name == Kubuntu ]] && desktop=KDE
[[ $name == "Pop!_OS" ]] && desktop=COSMIC
# O "docker exec" não passa pelo login: sem isto faltaria o /usr/games (Steam),
# que toda sessão de desktop tem no PATH.
path=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games
guest() {
  docker exec -u tester -w /home/tester/zw -e HOME=/home/tester -e USER=tester -e SHELL=/bin/bash \
    -e NO_COLOR=1 -e "PATH=$path" -e "XDG_CURRENT_DESKTOP=$desktop" "$container" "$@"
}
modules="${ZOREN_ISO_MODULES:-$HEADLESS_MODULES$extra}"

out="${ZOREN_REPORT_DIR:-$ROOT/docs/compat}"
report_start "$out/$id-iso.tsv"
first=0 second=0
guest bash install.sh --yes --modules "$modules" || first=$?
docker exec "$container" cat /home/tester/.zoren-workstation/logs/install.log >"$work/first.log"
report_summary "$work/first.log" "${row[@]}"
guest bash install.sh --yes --modules "$modules" >/dev/null 2>&1 || second=$?
if ((second != 0 && first == 0)); then
  report_row "${row[@]}" "segunda execução" falhou "instalador saiu com $second"
elif ((second == 0)); then
  report_row "${row[@]}" "segunda execução" passou
fi
cp "$work/first.log" "$out/$id-iso.log"

bash "$ROOT/scripts/gen-compat-doc.sh"
((first == 0 && second == 0)) || {
  echo "Houve falhas em $name $version: veja $out/$id-iso.tsv" >&2
  exit 1
}
