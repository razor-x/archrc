if ! "${has_gui:?}"; then
  SystemdDisable greetd
  return 0
fi

# Libraries
AddPackage libnotify # Library for sending desktop notifications
AddPackage polkit # Application development toolkit for controlling system-wide privileges

# Session

## Greeter
AddPackage greetd # Generic greeter daemon
AddPackage greetd-tuigreet # A console UI greeter for greetd
CopyFile /etc/greetd/config.toml
SystemdEnable greetd

# TODO: Switch to pass and pass-secret-service-bin and remove these PAM hooks.
AddPackage gnome-keyring # Stores passwords and encryption keys
cat >>"$(GetPackageOriginalFile greetd /etc/pam.d/greetd)" <<'EOF'
auth       optional     pam_gnome_keyring.so
session    optional     pam_gnome_keyring.so auto_start
EOF

## Locking
AddPackage swaylock # Screen locker for Wayland
AddPackage swayidle # Idle management daemon for Wayland

# Desktop

## Compositors
AddPackage mangowm # Lightweight, feature rich modern wayland compositor
AddPackage sway # Tiling Wayland compositor and replacement for the i3 window manager

## Portals
AddPackage xdg-desktop-portal-gtk # A backend implementation for xdg-desktop-portal using GTK
AddPackage xdg-desktop-portal-wlr # xdg-desktop-portal backend for wlroots

## UI
AddPackage fuzzel # Application launcher for wlroots based Wayland compositors
AddPackage lxqt-policykit # Graphical authentication agent for Polkit
AddPackage mako # Lightweight notification daemon for Wayland
AddPackage swaybg # Wallpaper tool for Wayland compositors
AddPackage waybar # Highly customizable Wayland bar for Sway and Wlroots based compositors

# Core

## Utilities
AddPackage wev # Wayland event viewer
AddPackage wl-clipboard # Command-line copy/paste utilities for Wayland
AddPackage wlr-randr # Utility to manage outputs of a Wayland compositor
AddPackage xdg-utils # Command line tools that assist applications with a variety of desktop integration tasks

## Screenshots
AddPackage flameshot # Screenshot and annotation tool
AddPackage grim # Screenshot utility for Wayland

# Fonts

AddPackage noto-fonts # Google Noto TTF fonts
AddPackage noto-fonts-cjk # Google Noto CJK fonts
AddPackage noto-fonts-emoji # Google Noto Color Emoji font
AddPackage ttf-firacode-nerd # Patched font Fira (Fura) Code from nerd fonts library

# Applications

## Terminals
AddPackage foot # Fast, lightweight, and minimalistic Wayland terminal emulator
AddPackage kitty # A modern, hackable, featureful, OpenGL-based terminal emulator

## Audio
AddPackage hyprpwcenter # A GUI PipeWire control center

## Web
AddPackage firefox # Fast, Private & Safe Web Browser
AddPackage firefox-developer-edition # Fast, Private & Safe Web Browser (Developer Edition)
AddPackage --foreign helium-browser-bin # Private, fast, and honest web browser based on Chromium (Latest/Stable)
