#!/bin/bash

set -o errexit -o nounset -o pipefail

die() {
  echo "-- [Error] $1" >&2
  exit 1
}

main() {
  local name=${1:-} media isos iso

  if [[ -z $name ]]; then
    read -r -p 'VM name: ' name
  fi
  if (($# > 1)) || [[ ! $name =~ ^[[:alnum:]][[:alnum:]_.-]*$ ]]; then
    die "Usage: $0 [VM_NAME]"
  fi

  media=${XDG_DATA_HOME:-$HOME/.local/share}/libvirt/media
  shopt -s nullglob
  isos=("$media"/archlinux-????.??.??-x86_64.iso)
  if ((${#isos[@]} == 0)); then
    die "No dated Arch Linux x86_64 ISO in $media"
  fi
  iso=${isos[-1]}
  if [[ ! -f $iso || ! -r $iso ]]; then
    die "Cannot read $iso"
  fi

  virt-install --connect qemu:///session --name "$name" --virt-type kvm \
    --memory 4096 --vcpus 4 --cpu host-passthrough \
    --boot firmware=efi \
    --boot firmware.feature0.name=secure-boot,firmware.feature0.enabled=no \
    --sysinfo oemStrings.entry0=io.systemd.credential:vconsole.font=ter-p32n \
    --osinfo archlinux --cdrom "$iso" \
    --disk size=44,format=qcow2,bus=virtio \
    --network user,model=virtio \
    --graphics spice,listen=none,gl.enable=yes \
    --video virtio,model.acceleration.accel3d=yes \
    --noautoconsole

  virt-manager --fork --connect qemu:///session --show-domain-console "$name"
}

main "$@"
