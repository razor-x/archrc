if "${is_kvm:?}"; then
  AddPackage qemu-guest-agent # QEMU Guest Agent
  if "${has_gui:?}"; then
    AddPackage spice-vdagent # Spice agent for Linux guests

    # UPSTREAM: Use software cursors because VirGL can flip the cursor image.
    # https://github.com/swaywm/sway/issues/6581
    printf 'WLR_NO_HARDWARE_CURSORS DEFAULT=1\n' >> \
      "$(CreateFile --no-clobber /etc/security/pam_env.conf)"
  fi
else
  AddPackage qemu-desktop # A QEMU setup for desktop environments
  AddPackage edk2-ovmf # UEFI firmware for virtual machines
  AddPackage virt-manager # Desktop user interface for managing virtual machines
fi
