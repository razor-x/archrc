#!/bin/bash

set -o errexit -o nounset -o pipefail

log() {
  echo "-- [${2:-}] ${1:-}"
}

die() {
  log "$1" 'Error' >&2
  exit 1
}

create_vm() {
  local name=$1 disk=$2 iso=$3

  VBoxManage createvm --name "$name" \
    --platform-architecture x86 --ostype ArchLinux_64 --register

  VBoxManage modifyvm "$name" \
    --memory 4096 --cpus 2 --firmware efi --ioapic on \
    --x86-x2apic on --x86-pae off --rtc-use-utc on \
    --graphicscontroller vmsvga --vram 256 --accelerate-3d on \
    --usb-xhci on --mouse usbtablet \
    --nic1 bridged --nic-type1 82540EM --bridge-adapter1 wlan0 \
    --audio-controller hda --audio-codec stac9221 --audio-driver default \
    --audio-enabled on --audio-in on --audio-out on

  VBoxManage createmedium disk --filename "$disk" \
    --sizebyte 46891335680 --format VDI --variant Standard

  VBoxManage storagectl "$name" --name SATA --add sata \
    --controller IntelAhci --portcount 1 --hostiocache off
  VBoxManage storageattach "$name" --storagectl SATA \
    --port 0 --device 0 --type hdd --medium "$disk"

  VBoxManage storagectl "$name" --name IDE --add ide \
    --controller PIIX4 --hostiocache on
  VBoxManage storageattach "$name" --storagectl IDE \
    --port 0 --device 0 --type dvddrive --medium emptydrive
  VBoxManage storageattach "$name" --storagectl IDE \
    --port 0 --device 0 --type dvddrive --medium "$iso"

  VBoxManage setextradata "$name" GUI/Scale true
}

main() {
  local name=${1:-} base isos iso

  if [[ -z $name ]]; then
    read -r -p 'VM name: ' name
  fi
  if (($# > 1)) || [[ ! $name =~ ^[[:alnum:]][[:alnum:]_.-]*$ ]]; then
    die "Usage: $0 [VM_NAME]"
  fi

  base=$(LC_ALL=C VBoxManage list systemproperties |
    awk 'sub(/^Default machine folder:[[:space:]]*/, "") { print }')
  if [[ $base != /* ]]; then
    die 'Cannot determine the VirtualBox default machine folder.'
  fi
  if [[ -e $base/$name || -L $base/$name ]]; then
    die "Already exists: $base/$name"
  fi

  shopt -s nullglob
  isos=("$base"/media/archlinux-????.??.??-x86_64.iso)
  if ((${#isos[@]} == 0)); then
    die "No dated Arch Linux x86_64 ISO in $base/media"
  fi
  iso=${isos[-1]}
  if [[ ! -f $iso || ! -r $iso ]]; then
    die "Cannot read $iso"
  fi

  create_vm "$name" "$base/$name/$name.vdi" "$iso"
  log "Created $name with installer $iso" 'VirtualBox'
}

main "$@"
