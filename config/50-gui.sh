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

# Fonts

AddPackage noto-fonts # Google Noto TTF fonts

# Applications

AddPackage firefox # Fast, Private & Safe Web Browser
AddPackage foot # Fast, lightweight, and minimalistic Wayland terminal emulator
AddPackage kitty # A modern, hackable, featureful, OpenGL-based terminal emulator
