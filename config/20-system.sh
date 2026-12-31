# OS

## Arch Linux
AddPackage base # Minimal package set to define a basic Arch Linux installation
AddPackage base-devel # Basic tools to build Arch Linux packages
AddPackage linux # The Linux kernel and modules
AddPackage linux-firmware # Firmware files for Linux - Default set
AddPackage linux-headers # Headers and scripts for building modules for the Linux kernel

## Storage
AddPackage cryptsetup # Userspace tools for dm-crypt and LUKS
AddPackage lvm2 # Logical Volume Manager 2 utilities

## Boot
CopyFileTo "/etc/fstab.${hostname:?}" /etc/fstab
CopyFileTo "/boot/loader/entries/arch.$hostname.conf" \
  /boot/loader/entries/arch.conf 600
CopyFile /boot/loader/loader.conf 600

## Locale
CopyFile /etc/locale.conf
sed --in-place \
  's/^#\(en_US.UTF-8\)/\1/g' \
  "$(GetPackageOriginalFile glibc /etc/locale.gen)"

## Time
SystemdEnable systemd-timesyncd

## Location
AddPackage geoclue # Modular geoinformation service built on the D-Bus messaging system
AddPackage libnotify # Library for sending desktop notifications
CopyFile /etc/geoclue/conf.d/90-static.conf

## Accessibility
AddPackage darkman # Framework for dark-mode and light-mode transitions on Linux desktop

## Console
AddPackage foot-terminfo # Extra non-standard terminfo files for foot, a Wayland terminal emulator
AddPackage ghostty-terminfo # Terminfo for ghostty
AddPackage kitty-terminfo # Terminfo for kitty, an OpenGL-based terminal emulator
AddPackage rlwrap # Adds readline-style editing and history to programs
AddPackage terminus-font # Monospace bitmap font (for X11 and console)
CopyFile /etc/vconsole.conf

## Keyboard
AddPackage kbd # Keyboard and console utilities, including setleds
CopyFile /etc/udev/hwdb.d/90-matebook-keyboard.hwdb
CopyFile /etc/systemd/system/numlock.service
SystemdEnable numlock

## Backlight
AddPackage brightnessctl # Lightweight brightness control tool

## Audio
AddPackage pipewire # Low-latency audio/video router and processor
AddPackage pipewire-alsa # Low-latency audio/video router and processor - ALSA configuration
AddPackage pipewire-jack # Low-latency audio/video router and processor - JACK replacement
AddPackage pipewire-pulse # Low-latency audio/video router and processor - PulseAudio replacement
AddPackage wireplumber # Session / policy manager implementation for PipeWire

## Printing
AddPackage cups # OpenPrinting CUPS daemon
SystemdEnable cups.socket

## Network
CopyFile /etc/systemd/network/10-dhcp.network
SystemdEnable systemd-networkd

## Bluetooth
if "${has_bluetooth:?}"; then
  AddPackage bluez # Daemons for the Bluetooth protocol stack
  AddPackage bluez-utils # Bluetooth command-line utilities
  SystemdEnable bluetooth.service
fi

## Wi-Fi
if "${has_wifi:?}"; then
  AddPackage iwd # Internet Wireless Daemon
  SystemdEnable iwd
fi

## DNS
CopyFile /etc/systemd/resolved.conf.d/99-fallback.conf
CreateLink /etc/resolv.conf ../run/systemd/resolve/stub-resolv.conf
SystemdEnable systemd-resolved

# Packages

## Config
sed --in-place --file="${BASH_SOURCE[0]%/*}/pacman.sed" \
  "$(GetPackageOriginalFile pacman /etc/makepkg.conf)" \
  "$(GetPackageOriginalFile pacman /etc/pacman.conf)"

## paccache
AddPackage pacman-contrib # Contributed scripts and tools for pacman systems
SystemdEnable paccache.timer

## Reflector
AddPackage reflector # A Python 3 module and script to retrieve and filter the latest Pacman mirror list.
CopyFile /etc/xdg/reflector/reflector.conf
SystemdEnable reflector.timer

# pkgfile
AddPackage pkgfile # A tool to search for files in official repository packages
SystemdEnable pkgfile-update.timer

## Paru
AddPackage --foreign paru-bin # Feature packed AUR helper
CopyFile /etc/paru.conf

# Security

## sudo
AddPackage sudo # Give certain users the ability to run some commands as root
CopyFile /etc/sudoers.d/00_defaults 440
CopyFile /etc/sudoers.d/01_root 440
CopyFile /etc/sudoers.d/02_commands 440

## Polkit
AddPackage polkit # Application development toolkit for controlling system-wide privileges

## PAM
CopyFile /etc/security/faillock.conf
CopyFile /etc/security/pam_env.conf

## nftables
AddPackage nftables # Netfilter tables userspace tools
CopyFile /etc/nftables.conf
SystemdEnable nftables

## SSH
AddPackage openssh # SSH protocol implementation for remote login, command execution and file transfer
SystemdEnable sshd
CopyFile /etc/ssh/ssh_known_hosts
CopyFile /etc/ssh/sshd_config.d/99-auth.conf
CopyFile /etc/ssh/sshd_config.d/99-env.conf
CopyFile /etc/ssh/sshd_config.d/99-network.conf

# Performance

## inotify
CopyFile /etc/sysctl.d/99-inotify.conf

## journald
CopyFile /etc/systemd/journald.conf.d/99-size.conf

## OOM
SystemdEnable systemd-oomd
