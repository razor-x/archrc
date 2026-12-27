if ! "${has_gui:?}"; then
  SystemdDisable greetd
  return 0
fi

# Login

AddPackage greetd # Generic greeter daemon
AddPackage greetd-tuigreet # A console UI greeter for greetd
CopyFile /etc/greetd/config.toml
SystemdEnable greetd

# Wayland

AddPackage mangowm # Lightweight, feature rich modern wayland compositor
AddPackage sway # Tiling Wayland compositor and replacement for the i3 window manager
AddPackage polkit # Application development toolkit for controlling system-wide privileges
AddPackage wl-clipboard # Command-line copy/paste utilities for Wayland
AddPackage xdg-desktop-portal-gtk # A backend implementation for xdg-desktop-portal using GTK
AddPackage xdg-desktop-portal-wlr # xdg-desktop-portal backend for wlroots
AddPackage xdg-utils # Command line tools that assist applications with a variety of desktop integration tasks

# Fonts

AddPackage noto-fonts # Google Noto TTF fonts
AddPackage ttf-firacode-nerd # Patched font Fira (Fura) Code from nerd fonts library

# Applications

AddPackage firefox # Fast, Private & Safe Web Browser
AddPackage foot # Fast, lightweight, and minimalistic Wayland terminal emulator
AddPackage hyprpwcenter # A GUI PipeWire control center
AddPackage kitty # A modern, hackable, featureful, OpenGL-based terminal emulator
