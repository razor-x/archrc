#!/bin/bash

set -o errexit -o nounset -o pipefail

readonly REPO='razor-x/archrc'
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
  log 'Synchronizing (up to 90 seconds)' 'System clock'
  timedatectl set-ntp true
  if ! timeout 90 systemctl start systemd-time-wait-sync.service; then
    die 'Could not synchronize the clock. Check the network.'
  fi
  log 'Synchronized' 'System clock'

  log 'Setting' 'Hardware clock'
  hwclock --systohc --utc
  log 'Set' 'Hardware clock'

  log 'Ranking by speed' "Arch Linux mirrors in $MIRROR_COUNTRY"
  reflector --latest 5 --country "$MIRROR_COUNTRY" --protocol https \
    --sort rate --save /etc/pacman.d/mirrorlist
  log 'Ranked' "Arch Linux mirrors in $MIRROR_COUNTRY"
}

prepare_disk() {
  local efi_options=$1 disk confirmation mounts prefix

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

  log 'Partitioning' "$disk"
  sfdisk --lock=yes --wipe=always --wipe-partitions=always "$disk" <<EOF
label: gpt

size=$EFI_SIZE, type=uefi
size=$SWAP_SIZE, type=swap
type=linux
EOF

  udevadm settle
  log 'Partitioned' "$disk"

  prefix=$disk
  if [[ $disk == *[0-9] ]]; then
    prefix+=p
  fi

  log 'Formatting' "Partitions on $disk"
  mkfs.fat -F 32 -n boot "${prefix}1"
  mkswap "${prefix}2"
  mkfs.ext4 -L root "${prefix}3"
  log 'Formatted' "Partitions on $disk"

  log 'Mounting' 'Filesystems'
  mount "${prefix}3" /mnt
  mount --mkdir --options "$efi_options" "${prefix}1" /mnt/boot
  log 'Mounted' 'Filesystems'

  log 'Enabling' 'Swap'
  swapon "${prefix}2"
  log 'Enabled' 'Swap'
}

install_system() {
  local hostname=$1 username=$2 branch=$3

  log 'Installing' 'Base packages'
  pacstrap -K /mnt base base-devel linux linux-firmware git inetutils
  log 'Installed' 'Base packages'

  log 'Generating' 'fstab'
  genfstab -U /mnt >/mnt/etc/fstab
  log 'Generated' 'fstab'

  log 'Installing' 'systemd-boot'
  arch-chroot -S /mnt bootctl install
  log 'Installed' 'systemd-boot'

  log 'Linking' 'resolv.conf'
  ln --symbolic --force \
    ../run/systemd/resolve/stub-resolv.conf /mnt/etc/resolv.conf
  log 'Linked' 'resolv.conf'

  log 'Setting' 'Hostname'
  arch-chroot /mnt hostname "$hostname"
  log 'Set' 'Hostname'

  log 'Setting' 'Root password'
  arch-chroot /mnt passwd root
  log 'Set' 'Root password'

  log 'Creating' "User $username"
  arch-chroot /mnt useradd --create-home --groups wheel "$username"
  log 'Created' "User $username"

  log 'Setting' "Password for $username"
  arch-chroot /mnt passwd "$username"
  log 'Set' "Password for $username"

  log 'Cloning' 'archrc repository'
  arch-chroot /mnt su --login --command \
    "$(printf 'git clone --branch %q -- %q config/archrc' \
      "$branch" "https://github.com/$REPO.git")" "$username"
  log 'Cloned' 'archrc repository'

  log 'Configuring' 'sudo'
  local sudoers="/mnt/home/$username/config/archrc/config/files/etc/sudoers.d"
  install -D --mode=0440 --target-directory=/mnt/etc/sudoers.d \
    "$sudoers"/{00_defaults,01_root}
  arch-chroot /mnt visudo --check
  log 'Configured' 'sudo'
}

main() {
  local hostname username branch=main
  local efi_options='fmask=0177,dmask=0077'

  if [[ $EUID != 0 || ! -d /run/archiso || ! -d /sys/firmware/efi ]]; then
    die 'Run as root from the Arch ISO booted in UEFI mode.'
  fi

  if [[ ! -t 0 ]]; then
    die 'Run from an interactive terminal.'
  fi

  log 'Provisioning' 'archrc'

  if [[ ${1:-} == --branch && -n ${2:-} && $2 != -* ]]; then
    branch=$2
    shift 2
  fi

  if (($# == 0)); then
    if mountpoint --quiet /mnt; then
      die '/mnt is already mounted. Use --mounted to keep your filesystems.'
    fi
  elif [[ $# == 1 && $1 == --mounted ]]; then
    if ! mountpoint --quiet /mnt; then
      die 'Mount the root filesystem at /mnt.'
    fi
    if ! findmnt --mountpoint /mnt/boot --types vfat \
      --options "$efi_options" >/dev/null; then
      die "Mount the EFI partition at /mnt/boot with --options $efi_options."
    fi
    if [[ -e /mnt/etc ]]; then
      die 'The root filesystem already contains /etc.'
    fi
  else
    die "Usage: $0 [--branch NAME] [--mounted]"
  fi

  log "Checking branch $branch" 'GitHub'
  if ! curl --fail --silent --show-error --max-time 10 \
    --variable "branch=$branch" --expand-url \
    "https://api.github.com/repos/$REPO/git/ref/heads/{{branch:url}}" |
    jq --exit-status --arg branch "$branch" \
      '.ref == ("refs/heads/" + $branch)' >/dev/null; then
    die "Could not verify branch '$branch' in $REPO."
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
    prepare_disk "$efi_options"
  fi
  install_system "$hostname" "$username" "$branch"

  log 'Provisioned' 'archrc'
  log "Entering as $username" 'Installed system'
  log 'Run ./bootstrap.sh and just apply --yes before rebooting.' 'archrc'
  exec arch-chroot -r /mnt su --login --session-command \
    'cd config/archrc && exec bash -i' "$username"
}

main "$@"
