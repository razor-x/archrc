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

AddPackage mangowm # Lightweight, feature rich modern Wayland compositor
AddPackage sway # Tiling Wayland compositor and replacement for i3
AddPackage polkit # System privilege control
AddPackage foot # Wayland terminal emulator
