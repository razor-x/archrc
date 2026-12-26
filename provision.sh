#!/bin/bash

set -o errexit
set -o nounset
set -o pipefail

log() {
  echo "-- [${2:-}] ${1:-}"
}

die() {
  log "$1" 'Error' >&2
  exit 1
}

prepare_live_system() {
  timedatectl set-ntp true
  timeout 90 systemctl start systemd-time-wait-sync.service ||
    die 'Could not synchronize the clock. Check the network.'
  hwclock --systohc --utc
  reflector --latest 5 --country US --protocol https --sort rate \
    --save /etc/pacman.d/mirrorlist
}

prepare_disk() {
  local disk confirmation mounts prefix
  lsblk --nodeps --output PATH,SIZE,MODEL,SERIAL,TYPE --filter 'TYPE == "disk"'
  read -r -p 'Target disk (full path): ' disk
  [[ $disk == /dev/* && $(lsblk --nodeps --noheadings --raw \
    --output PATH,TYPE,RO "$disk") == "$disk disk 0" ]] ||
    die 'Select a writable whole disk from the list.'

  mounts=$(lsblk --noheadings --raw --output MOUNTPOINTS "$disk")
  [[ -z $mounts ]] || die 'The disk or one of its partitions is in use.'
  lsblk --output PATH,SIZE,MODEL,SERIAL,FSTYPE "$disk"
  log "All data on $disk will be erased." 'Warning'
  log '2 GiB EFI, 4 GiB swap, remaining space ext4 root.' 'New GPT'
  read -r -p "Type 'erase $disk' to continue: " confirmation
  [[ $confirmation == "erase $disk" ]] || die 'Cancelled.'

  sfdisk --lock=yes --wipe=always --wipe-partitions=always "$disk" <<EOF
label: gpt

size=2GiB, type=uefi
size=4GiB, type=swap
type=linux
EOF
  udevadm settle

  prefix=$disk
  if [[ $disk == *[0-9] ]]; then
    prefix+=p
  fi
  mkfs.fat -F 32 -n boot "${prefix}1"
  mkswap "${prefix}2"
  mkfs.ext4 -L root "${prefix}3"
  mount "${prefix}3" /mnt
  mount --mkdir "${prefix}1" /mnt/boot
  swapon "${prefix}2"
}

install_system() {
  local hostname=$1 username=$2
  pacstrap -K /mnt base base-devel linux linux-firmware git inetutils
  genfstab -U /mnt >/mnt/etc/fstab
  arch-chroot -S /mnt bootctl install
  ln --symbolic --force \
    ../run/systemd/resolve/stub-resolv.conf /mnt/etc/resolv.conf
  arch-chroot /mnt hostname "$hostname"
  arch-chroot /mnt passwd root
  arch-chroot /mnt useradd --create-home --groups wheel "$username"
  arch-chroot /mnt passwd "$username"
  arch-chroot /mnt su --login --command \
    'git clone https://github.com/razor-x/archrc.git config/archrc' "$username"
  install -D --mode=0440 \
    "/mnt/home/$username/config/archrc/config/files/etc/sudoers.d/01_root" \
    /mnt/etc/sudoers.d/01_root
  arch-chroot /mnt visudo --check
}

main() {
  local hostname username
  [[ $EUID == 0 && -d /run/archiso && -d /sys/firmware/efi ]] ||
    die 'Run as root from the Arch ISO booted in UEFI mode.'
  [[ -t 0 ]] || die 'Run from an interactive terminal.'
  if (($# == 0)); then
    if mountpoint --quiet /mnt; then
      die '/mnt is already mounted. Use --mounted to keep your filesystems.'
    fi
  elif [[ $# == 1 && $1 == --mounted ]]; then
    mountpoint --quiet /mnt || die 'Mount the root filesystem at /mnt.'
    findmnt --mountpoint /mnt/boot --types vfat >/dev/null ||
      die 'Mount the EFI system partition at /mnt/boot.'
    [[ ! -e /mnt/etc ]] || die 'The root filesystem already contains /etc.'
  else
    die "Usage: $0 [--mounted]"
  fi

  read -r -p 'Hostname: ' hostname
  [[ $hostname =~ ^[a-z0-9][a-z0-9-]{0,62}$ && $hostname != *- ]] ||
    die 'Use a lowercase hostname without a trailing hyphen.'
  read -r -p 'Username: ' username
  [[ $username =~ ^[a-z_][a-z0-9_-]{0,31}$ && $username != root ]] ||
    die 'Enter a valid non-root username.'

  prepare_live_system
  if (($# == 0)); then
    prepare_disk
  fi
  install_system "$hostname" "$username"
  log 'Run ./bootstrap.sh and just apply before rebooting.' 'archrc'
  exec arch-chroot /mnt su --login --session-command \
    'cd config/archrc && exec bash -i' "$username"
}

main "$@"
