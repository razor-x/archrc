#!/bin/bash

# shellcheck disable=SC2064,SC2086

set -o errexit
set -o nounset
set -o pipefail

puts() {
  echo "-- [${2:-}] ${1:-}"
}

set_hostname() {
  hostname="$(uname --nodename)"
  puts 'Setting' 'Hostname'
  echo "$hostname" | sudo tee /etc/hostname
  puts 'Set' 'Hostname'
}

set_clock() {
  puts 'Setting' 'Hardware clock'
  sudo hwclock --systohc
  puts 'Set' 'Hardware clock'

  puts 'Setting' 'Time zone'
  sudo ln --symbolic --force \
    /usr/share/zoneinfo/America/Los_Angeles /etc/localtime
  puts 'Set' 'Time zone'
}

copy_fstab() {
  puts 'Save' 'fstab'
  hostname="$(uname --nodename)"
  cp /etc/fstab "config/files/etc/fstab.${hostname,,}"
  puts 'Saved' 'fstab'
}

generate_loader_entry() {
  local root entry
  puts 'Generate' 'Arch loader entry'
  root=$(findmnt --fstab --mountpoint / --noheadings --output SOURCE)
  if [[ ! $root =~ ^UUID=[[:xdigit:]-]+$ ]]; then
    echo 'Expected a root filesystem UUID in /etc/fstab' >&2
    exit 1
  fi
  entry="config/files/boot/loader/entries/arch.${hostname,,}.conf"
  if [[ ! -f $entry ]]; then
    cp config/files/boot/loader/entries/arch.conf.in "$entry"
  fi
  sed --in-place "s/root=UUID=[^[:space:]]*/root=$root/" "$entry"
  puts 'Generated' 'Arch loader entry'
}

initialize_pacman_keyring() {
  puts 'Initializing' 'Keyring'
  sudo pacman-key --init
  sudo pacman-key --populate archlinux
  puts 'Initialized' 'Keyring'
}

generate_locale() {
  puts 'Generating' 'Locale'
  sudo cp config/files/etc/locale.conf /etc/locale.conf
  sudo cp config/files/etc/locale.gen /etc/locale.gen
  sudo locale-gen
  export "$(cat /etc/locale.conf)"
  puts 'Generated' 'Locale'
}

generate_ssh_key() {
  privkey="${1:-}"

  if [[ -z "$privkey" ]]; then
    echo 'Output path for SSH private key was empty'
    exit 3
  fi

  puts 'Generating' 'SSH key'
  ssh-keygen -t ed25519 -f "$privkey" -N "" -C \
    "$(whoami)@$(uname --nodename)-$(date --iso-8601)"
  puts 'Generated' 'SSH key'
}

install_paru() (
  puts 'Installing' 'Paru'
  temp_dir=$(mktemp --directory)
  trap 'rm --recursive --force "$temp_dir"' EXIT
  trap 'exit 1' HUP INT TERM PIPE
  sudo pacman --sync --needed --noconfirm base-devel git
  cd "$temp_dir"
  git clone https://aur.archlinux.org/paru-bin.git
  cd paru-bin
  makepkg --syncdeps --install --noconfirm
  puts 'Installed' 'Paru'
)

install_aconfmgr() (
  puts 'Installing' 'aconfmgr'
  temp_dir=$(mktemp --directory)
  trap 'rm --recursive --force "$temp_dir"' EXIT
  trap 'exit 1' HUP INT TERM PIPE
  sudo pacman --sync --needed --noconfirm base-devel git
  cd "$temp_dir"
  git clone https://aur.archlinux.org/aconfmgr-git.git
  cd aconfmgr-git
  makepkg --syncdeps --install --noconfirm
  puts 'Installed' 'aconfmgr'
)

update_repo_remote() (
  puts 'Update' 'Repository remote URL'
  git remote set-url origin 'git@github.com:razor-x/archrc.git'
  puts 'Updated' 'Repository remote URL'
)

main() {
  if [[ $EUID -eq 0 ]]; then
    echo 'Must not run as root.'
    exit 1
  fi

  echo '==== AUTHENTICATING FOR archrc ./bootstrap.sh ===='
  echo 'Authentication is required to bootstrap configuration.'
  echo "Authenticating as: $(whoami)"
  sudo echo
  echo '==== AUTHENTICATING COMPLETE ===='

  puts 'Bootstrapping' 'archrc'

  set_hostname
  set_clock

  copy_fstab
  generate_loader_entry

  initialize_pacman_keyring

  privkey="$HOME/.ssh/id_ed25519"
  if [[ -f "$privkey" ]]; then
    puts 'Skipping' 'SSH key generation'
  else
    sudo pacman --sync --noconfirm git openssh
    generate_ssh_key $privkey
  fi

  sudo pacman --sync --refresh --refresh

  generate_locale
  install_paru
  install_aconfmgr
  aconfmgr --config config check
  update_repo_remote

  sudo pacman --sync --noconfirm just

  puts 'Bootstrapped' 'archrc'
}

main
exit
