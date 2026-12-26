#!/bin/bash

set -o errexit -o nounset -o pipefail

readonly REPO_URL='https://github.com/razor-x/archrc.git'
readonly MIRROR_COUNTRY='US'
readonly EFI_SIZE='2GiB'
readonly SWAP_SIZE='4GiB'

log() {
  echo "-- [${2:-}] ${1:-}"
}

die() {
  log "$1" 'Error' >&2
  exit 1
}

prepare_live_system() {
  timedatectl set-ntp true
  if ! timeout 90 systemctl start systemd-time-wait-sync.service; then
    die 'Could not synchronize the clock. Check the network.'
  fi
  hwclock --systohc --utc
  reflector --latest 5 --country "$MIRROR_COUNTRY" --protocol https \
    --sort rate --save /etc/pacman.d/mirrorlist
}

prepare_disk() {
  local disk confirmation mounts prefix

  lsblk --nodeps --output PATH,SIZE,MODEL,SERIAL,TYPE --filter 'TYPE == "disk"'
  read -r -p 'Target disk (full path): ' disk
  if [[ $disk != /dev/* || $(lsblk --nodeps --noheadings --raw \
    --output PATH,TYPE,RO "$disk") != "$disk disk 0" ]]; then
    die 'Select a writable whole disk from the list.'
  fi

  mounts=$(lsblk --noheadings --raw --output MOUNTPOINTS "$disk")
  if [[ -n $mounts ]]; then
    die 'The disk or one of its partitions is in use.'
  fi
  lsblk --output PATH,SIZE,MODEL,SERIAL,FSTYPE "$disk"

  log "All data on $disk will be erased." 'Warning'
  log "$EFI_SIZE EFI, $SWAP_SIZE swap, remaining space ext4 root." 'New GPT'

  read -r -p "Type 'erase $disk' to continue: " confirmation
  if [[ $confirmation != "erase $disk" ]]; then
    die 'Cancelled.'
  fi

  sfdisk --lock=yes --wipe=always --wipe-partitions=always "$disk" <<EOF
label: gpt

size=$EFI_SIZE, type=uefi
size=$SWAP_SIZE, type=swap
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
    "$(printf 'git clone -- %q config/archrc' "$REPO_URL")" "$username"
  install -D --mode=0440 \
    "/mnt/home/$username/config/archrc/config/files/etc/sudoers.d/01_root" \
    /mnt/etc/sudoers.d/01_root
  arch-chroot /mnt visudo --check
}

main() {
  local hostname username

  if [[ $EUID != 0 || ! -d /run/archiso || ! -d /sys/firmware/efi ]]; then
    die 'Run as root from the Arch ISO booted in UEFI mode.'
  fi

  if [[ ! -t 0 ]]; then
    die 'Run from an interactive terminal.'
  fi

  if ! curl --fail --silent --show-error --head --location --max-time 10 \
    "$REPO_URL" >/dev/null; then
    die 'Could not reach the internet. Check the network and system clock.'
  fi

  if (($# == 0)); then
    if mountpoint --quiet /mnt; then
      die '/mnt is already mounted. Use --mounted to keep your filesystems.'
    fi
  elif [[ $# == 1 && $1 == --mounted ]]; then
    if ! mountpoint --quiet /mnt; then
      die 'Mount the root filesystem at /mnt.'
    fi
    if ! findmnt --mountpoint /mnt/boot --types vfat >/dev/null; then
      die 'Mount the EFI system partition at /mnt/boot.'
    fi
    if [[ -e /mnt/etc ]]; then
      die 'The root filesystem already contains /etc.'
    fi
  else
    die "Usage: $0 [--mounted]"
  fi

  read -r -p 'Hostname: ' hostname
  if [[ ! $hostname =~ ^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}$ || $hostname == *- ]]; then
    die 'Use 1-63 letters, digits or hyphens. Start and end with alphanumerics.'
  fi

  read -r -p 'Username: ' username
  if [[ ! $username =~ ^[a-z_][a-z0-9_-]{0,31}$ || $username == root ]]; then
    die 'Enter a valid non-root username.'
  fi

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
