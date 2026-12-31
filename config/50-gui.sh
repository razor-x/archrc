if ! "${has_gui:?}"; then
  SystemdDisable greetd
  return 0
fi

# Session

## Greeter
AddPackage greetd # Generic greeter daemon
AddPackage greetd-tuigreet # A console UI greeter for greetd
AddPackage uwsm # A standalone Wayland session manager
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
AddPackage xdg-desktop-portal # Desktop integration portals for sandboxed apps
AddPackage xdg-desktop-portal-gtk # A backend implementation for xdg-desktop-portal using GTK
AddPackage xdg-desktop-portal-wlr # xdg-desktop-portal backend for wlroots

## UI
AddPackage fuzzel # Application launcher for wlroots based Wayland compositors
AddPackage gammastep # Adjust screen color temperature based on location and time of day
AddPackage lxqt-policykit # Graphical authentication agent for Polkit
AddPackage mako # Lightweight notification daemon for Wayland
AddPackage swaybg # Wallpaper tool for Wayland compositors
AddPackage waybar # Highly customizable Wayland bar for Sway and Wlroots based compositors

# Core

## Utilities
AddPackage libappindicator # GTK 3 application indicators for the system tray
AddPackage python-gobject # Python bindings for GLib/GObject/GIO/GTK
AddPackage wev # Wayland event viewer
AddPackage wl-clipboard # Command-line copy/paste utilities for Wayland
AddPackage wlr-randr # Utility to manage outputs of a Wayland compositor
AddPackage wtype # xdotool type for wayland
AddPackage xdg-utils # Command line tools that assist applications with a variety of desktop integration tasks

## Screenshots
AddPackage flameshot # Screenshot and annotation tool
AddPackage grim # Screenshot utility for Wayland

# Fonts

## General
AddPackage noto-fonts # Google Noto TTF fonts
AddPackage noto-fonts-cjk # Google Noto CJK fonts
AddPackage noto-fonts-emoji # Google Noto Color Emoji font
AddPackage ttf-dejavu # Extended Bitstream Vera font family

## Desktop
AddPackage cantarell-fonts # Humanist sans serif font
AddPackage inter-font # A typeface designed for user interfaces
AddPackage ttf-opensans # Open Sans font family
AddPackage ttf-roboto # Google's signature family of fonts
AddPackage ttf-ubuntu-font-family # Ubuntu font family

## Typography
AddPackage adobe-source-sans-fonts # Adobe Source Sans
AddPackage adobe-source-serif-fonts # Adobe Source Serif
AddPackage tex-gyre-fonts # Substitute PostScript fonts in OpenType format
AddPackage ttf-gentium-plus # Gentium Plus with extended Latin and Cyrillic support
AddPackage ttf-ibm-plex # IBM Plex Mono, Sans, and Serif
AddPackage ttf-lato # Lato sans serif font family

## Programming
AddPackage adobe-source-code-pro-fonts # Adobe Source Code Pro
AddPackage ttf-firacode-nerd # Patched font Fira (Fura) Code from nerd fonts library
AddPackage ttf-inconsolata # Inconsolata monospace font
AddPackage ttf-jetbrains-mono # Typeface for developers, by JetBrains
AddPackage ttf-monoid # A customisable coding font

## Microsoft compatibility
AddPackage ttf-caladea # Metric-compatible with Cambria
AddPackage ttf-carlito # Metric-compatible with Calibri
AddPackage ttf-liberation # Metric-compatible with Arial, Times New Roman, and Courier New
IgnorePackage --foreign ttf-ms-win11

## Icons
AddPackage otf-font-awesome # Font Awesome icons
AddPackage ttf-nerd-fonts-symbols-mono # Monospaced Nerd Fonts symbols

# Applications

## Documents
AddPackage foliate # A simple and modern GTK eBook reader
AddPackage zathura # Minimalistic document viewer
AddPackage zathura-cb # Adds comic book support to zathura
AddPackage zathura-djvu # Adds djvu support to zathura
AddPackage zathura-pdf-poppler # Adds pdf support to zathura by using the poppler engine
AddPackage zathura-ps # Adds ps support to zathura by using the libspectre library

## Editors
AddPackage neovide # No Nonsense Neovim Client in Rust

## Graphics
AddPackage swayimg # A lightweight image viewer for Wayland display servers

## Media
AddPackage mpv # a free, open source, and cross-platform media player
AddPackage vlc # Free and open source cross-platform multimedia player and framework
AddPackage vlc-plugin-ffmpeg # Free and open source cross-platform multimedia player and framework - FFMPEG plugins

## Network
AddPackage transmission-gtk # Fast, easy, and free BitTorrent client (GTK+ GUI)

## Security
AddPackage keepassxc # Cross-platform community-driven port of Keepass password manager

## Terminals
AddPackage foot # Fast, lightweight, and minimalistic Wayland terminal emulator
AddPackage kitty # A modern, hackable, featureful, OpenGL-based terminal emulator

## Web
AddPackage firefox # Fast, Private & Safe Web Browser
AddPackage firefox-developer-edition # Fast, Private & Safe Web Browser (Developer Edition)
AddPackage hunspell-en_us # US English Hunspell dictionaries
AddPackage --foreign helium-browser-bin # Private, fast, and honest web browser based on Chromium (Latest/Stable)
