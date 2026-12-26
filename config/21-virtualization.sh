if "${is_kvm:?}"; then
  AddPackage qemu-guest-agent # QEMU Guest Agent
  if "${has_gui:?}"; then
    AddPackage spice-vdagent # Spice agent for Linux guests
  fi
else
  AddPackage qemu-desktop # A QEMU setup for desktop environments
  AddPackage edk2-ovmf # UEFI firmware for virtual machines
  AddPackage virt-manager # Desktop user interface for managing virtual machines
  AddPackage virt-viewer # A lightweight interface for interacting with VMs
fi
