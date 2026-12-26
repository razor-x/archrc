#!/bin/bash

set -o errexit
set -o nounset
set -o pipefail

log() {
  echo "-- [${2:-}] ${1:-}"
}

die() {
  log "$1" 'Error' >&2
  exit "${2:-1}"
}

set_hostname() {
  local hostname=$1
  log 'Setting' 'Hostname'
  echo "$hostname" | sudo tee /etc/hostname
  log 'Set' 'Hostname'
}

set_clock() {
  log 'Setting' 'Hardware clock'
  sudo hwclock --systohc
  log 'Set' 'Hardware clock'

  log 'Setting' 'Time zone'
  sudo ln --symbolic --force \
    /usr/share/zoneinfo/America/Los_Angeles /etc/localtime
  log 'Set' 'Time zone'
}

copy_fstab() {
  local hostname=$1
  log 'Save' 'fstab'
  cp /etc/fstab "config/files/etc/fstab.${hostname,,}"
  log 'Saved' 'fstab'
}

generate_loader_entry() {
  local hostname=$1 root entry
  log 'Generate' 'Arch loader entry'
  root=$(findmnt --fstab --mountpoint / --noheadings --output SOURCE)
  if [[ ! $root =~ ^UUID=[[:xdigit:]-]+$ ]]; then
    die 'Expected a root filesystem UUID in /etc/fstab'
  fi
  entry="config/files/boot/loader/entries/arch.${hostname,,}.conf"
  if [[ ! -f $entry ]]; then
    cp config/files/boot/loader/entries/arch.conf.in "$entry"
  fi
  sed --in-place "s/root=UUID=[^[:space:]]*/root=$root/" "$entry"
  log 'Generated' 'Arch loader entry'
}

initialize_pacman_keyring() {
  log 'Initializing' 'Keyring'
  sudo pacman-key --init
  sudo pacman-key --populate archlinux
  log 'Initialized' 'Keyring'
}

generate_locale() {
  log 'Generating' 'Locale'
  sudo cp config/files/etc/locale.conf /etc/locale.conf
  sudo cp config/files/etc/locale.gen /etc/locale.gen
  sudo locale-gen
  export "$(cat /etc/locale.conf)"
  log 'Generated' 'Locale'
}

generate_ssh_key() {
  local privkey=${1:-}
  if [[ -z $privkey ]]; then
    die 'Output path for SSH private key was empty' 3
  fi
  local hostname=$2

  log 'Generating' 'SSH key'
  ssh-keygen -t ed25519 -f "$privkey" -N "" -C \
    "$(whoami)@$hostname-$(date --iso-8601)"
  log 'Generated' 'SSH key'
}

install_paru() (
  local temp_dir
  log 'Installing' 'Paru'
  temp_dir=$(mktemp --directory)
  trap 'rm --recursive --force "$temp_dir"' EXIT
  trap 'exit 1' HUP INT TERM PIPE
  sudo pacman --sync --needed --noconfirm base-devel git
  cd "$temp_dir"
  git clone https://aur.archlinux.org/paru-bin.git
  cd paru-bin
  makepkg --syncdeps --install --noconfirm
  log 'Installed' 'Paru'
)

install_aconfmgr() (
  local temp_dir
  log 'Installing' 'aconfmgr'
  temp_dir=$(mktemp --directory)
  trap 'rm --recursive --force "$temp_dir"' EXIT
  trap 'exit 1' HUP INT TERM PIPE
  sudo pacman --sync --needed --noconfirm base-devel git
  cd "$temp_dir"
  git clone https://aur.archlinux.org/aconfmgr-git.git
  cd aconfmgr-git
  makepkg --syncdeps --install --noconfirm
  log 'Installed' 'aconfmgr'
)

update_repo_remote() (
  log 'Update' 'Repository remote URL'
  git remote set-url origin 'git@github.com:razor-x/archrc.git'
  log 'Updated' 'Repository remote URL'
)

main() {
  local hostname privkey
  if [[ $EUID -eq 0 ]]; then
    die 'Must not run as root.'
  fi

  echo '==== AUTHENTICATING FOR archrc ./bootstrap.sh ===='
  echo 'Authentication is required to bootstrap configuration.'
  echo "Authenticating as: $(whoami)"
  sudo echo
  echo '==== AUTHENTICATING COMPLETE ===='

  log 'Bootstrapping' 'archrc'

  hostname=$(uname --nodename)
  set_hostname "$hostname"
  set_clock

  copy_fstab "$hostname"
  generate_loader_entry "$hostname"

  initialize_pacman_keyring

  privkey="$HOME/.ssh/id_ed25519"
  if [[ -f "$privkey" ]]; then
    log 'Skipping' 'SSH key generation'
  else
    sudo pacman --sync --noconfirm git openssh
    generate_ssh_key "$privkey" "$hostname"
  fi

  sudo pacman --sync --refresh --refresh

  generate_locale
  install_paru
  install_aconfmgr
  aconfmgr --config config check
  update_repo_remote

  sudo pacman --sync --noconfirm just

  log 'Bootstrapped' 'archrc'
}

main
exit
