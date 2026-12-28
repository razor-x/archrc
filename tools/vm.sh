#!/bin/bash

set -o errexit -o nounset -o pipefail

die() {
  echo "-- [Error] $1" >&2
  exit 1
}

create_vm() {
  local name=$1 media isos iso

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

  virt-install --connect "$uri" --name "$name" --virt-type kvm \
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
}

main() {
  local name=${1:-} action=${2:-} names state answer
  if [[ -z $name && -z $action ]]; then
    exec virt-manager --fork --connect "$uri"
  fi
  if (($# > 2)) || [[ ! $name =~ ^[[:alnum:]][[:alnum:]_.-]*$ ]] ||
    [[ -n $action && $action != --create && $action != --destroy ]]; then
    die 'Usage: just vm [--create | --destroy] NAME'
  fi
  if [[ $action == --destroy ]]; then
    exec virt-manager --fork --connect "$uri" --show-domain-delete "$name"
  fi

  names=$(virsh --connect "$uri" list --all --name)
  if grep -Fxq -- "$name" <<<"$names"; then
    state=$(LC_ALL=C virsh --connect "$uri" domstate "$name")
    if [[ $state == 'shut off' ]]; then
      virsh --connect "$uri" start "$name"
    fi
  else
    if [[ $action != --create ]]; then
      read -r -p "Create VM '$name'? [y/N] " answer
      [[ $answer =~ ^[Yy]([Ee][Ss])?$ ]] || return 0
    fi
    create_vm "$name"
  fi
  virt-manager --fork --connect "$uri" --show-domain-console "$name"
}

uri=qemu:///session
main "$@"
