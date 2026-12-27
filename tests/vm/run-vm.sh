#!/usr/bin/env bash
# Nível 2 da matriz de compatibilidade: instala em uma máquina virtual de verdade,
# com systemd, a partir da imagem de nuvem oficial (conferida pelo hash).
#   tests/vm/run-vm.sh ubuntu-lts | ubuntu | debian
# Precisa de KVM, qemu-system-x86, qemu-utils, cloud-image-utils e distro-info.
# A versão vem do distro-info, então acompanha os lançamentos sozinha.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=tests/report.sh
source "$ROOT/tests/report.sh"

# Módulos que não dependem de tela. Logins, dock, atalhos e KDE ficam de fora.
MODULES="${ZOREN_VM_MODULES:-update,git,docker,zsh,starship,eza,btop,nvm,node,pnpm,bun,php,composer,chrome,spotify,1password,warp,insomnia,obsidian,discord,vscode,cursor,flameshot,inkscape,obs,vlc,tailscale,claude,kiro,orca,opendeck,openlogi,openrgb,steam,ollama,fonts,firacode}"

id="${1:-}"
case $id in
  ubuntu-lts | ubuntu)
    flag=--stable
    [[ $id == ubuntu-lts ]] && flag=--lts
    codename="$(ubuntu-distro-info "$flag" -c)"
    version="$(ubuntu-distro-info "$flag" -r)"
    version="${version%% *}"
    name=Ubuntu
    base="https://cloud-images.ubuntu.com/releases/$codename/release"
    image="ubuntu-$version-server-cloudimg-amd64.img"
    sums=SHA256SUMS
    ;;
  debian)
    codename="$(debian-distro-info --stable -c)"
    version="$(debian-distro-info --stable -r)"
    name=Debian
    base="https://cloud.debian.org/images/cloud/$codename/latest"
    image="debian-$version-genericcloud-amd64.qcow2"
    sums=SHA512SUMS
    ;;
  *)
    echo "Uso: tests/vm/run-vm.sh ubuntu-lts|ubuntu|debian" >&2
    exit 2
    ;;
esac
[[ -w /dev/kvm ]] || {
  echo "Sem acesso a /dev/kvm." >&2
  exit 1
}

work="$(mktemp -d "${ZOREN_VM_DIR:-${TMPDIR:-/tmp}}/zoren-vm.XXXXXX")"
cleanup() {
  [[ -r "$work/qemu.pid" ]] && kill "$(cat "$work/qemu.pid")" 2>/dev/null
  rm -rf "$work"
}
trap cleanup EXIT

echo "▶ $name $version ($codename): baixando a imagem"
curl -fsSL --retry 3 -o "$work/$image" "$base/$image"
curl -fsSL --retry 3 -o "$work/$sums" "$base/$sums"
tool="${sums%SUMS}sum"
(cd "$work" && grep -E "[ *]$image\$" "$sums" | "${tool,,}" -c -) # sha256sum ou sha512sum
qemu-img create -q -f qcow2 -b "$work/$image" -F qcow2 "$work/disk.qcow2" 40G

ssh-keygen -q -t ed25519 -N '' -f "$work/key"
cat >"$work/user-data" <<CLOUD
#cloud-config
users:
  - name: tester
    shell: /bin/bash
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    ssh_authorized_keys: ["$(cat "$work/key.pub")"]
CLOUD
printf 'instance-id: zoren-test\nlocal-hostname: zoren-test\n' >"$work/meta-data"
cloud-localds "$work/seed.img" "$work/user-data" "$work/meta-data"

qemu-system-x86_64 -enable-kvm -cpu host -smp "${ZOREN_VM_CPUS:-4}" -m "${ZOREN_VM_MEMORY:-6144}" \
  -drive "file=$work/disk.qcow2,if=virtio" -drive "file=$work/seed.img,if=virtio,format=raw" \
  -netdev user,id=net,hostfwd=tcp:127.0.0.1:2222-:22 -device virtio-net-pci,netdev=net \
  -display none -serial "file:$work/console.log" -daemonize -pidfile "$work/qemu.pid"

opts=(-i "$work/key" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
guest() { ssh "${opts[@]}" -p 2222 tester@127.0.0.1 "$@"; }
for _ in {1..90}; do
  guest true 2>/dev/null && break
  sleep 4
done
guest true || {
  tail -30 "$work/console.log" >&2
  echo "A máquina virtual não respondeu." >&2
  exit 1
}
guest 'cloud-init status --wait >/dev/null || true'
arch="$(guest dpkg --print-architecture)"
row=("$name" "$version" "$arch" vm)

guest 'mkdir zw'
tar -C "$ROOT" -cf - install.sh lib modules profiles configs | guest 'tar -C zw -xf -'
out="${ZOREN_REPORT_DIR:-$ROOT/docs/compat}"
report_start "$out/$id-vm.tsv"

first=0 second=0
guest "cd zw && NO_COLOR=1 bash install.sh --yes --modules $MODULES" || first=$?
guest 'cat ~/.zoren-workstation/logs/install.log' >"$work/first.log"
report_summary "$work/first.log" "${row[@]}"
# Repetir não pode quebrar nada: só conferir o que já existe.
guest "cd zw && NO_COLOR=1 bash install.sh --yes --modules $MODULES >/dev/null 2>&1" || second=$?
if ((second != 0 && first == 0)); then
  report_row "${row[@]}" "segunda execução" falhou "instalador saiu com $second"
else
  ((second == 0)) && report_row "${row[@]}" "segunda execução" passou
fi
cp "$work/first.log" "$out/$id-vm.log"

bash "$ROOT/scripts/gen-compat-doc.sh"
((first == 0 && second == 0)) || {
  echo "Houve falhas em $name $version: veja $out/$id-vm.tsv" >&2
  exit 1
}
