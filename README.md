# Arch Linux Configuration

My Arch Linux configuration managed with [aconfmgr].

## Requirements

- [aconfmgr]: Installed automatically when bootstrapping a new system.
- [just]: Installed automatically when bootstrapping a new system.

[aconfmgr]: https://github.com/CyberShadow/aconfmgr
[just]: https://just.systems/

## Maintaining an existing Arch Linux system

Fully upgrade the system before running `just save` or `just apply`:

```console
$ sudo pacman -Syu
```

Save the current system configuration:

```console
$ just save
```

If this results in uncommitted changes to the `config` directory,
then there are unaccounted system changes.
The changes should be reviewed, sorted, documented, committed and pushed.

After incorporating these changes, apply the system configuration

```console
$ just apply
```

## Managing systemd units

Declare units alongside their packages with `SystemdEnable` or `SystemdDisable`.
For custom units and drop-ins, add the files under `config/files/etc/systemd/system/`
and declare each with `CopyFile`.
Leave enablement symlinks, aliases, and masks to `systemctl`.

To disable a unit, replace `SystemdEnable` with `SystemdDisable`.
Deleting the declaration leaves the unit in its current state.

The `just apply` task enables or disables units after `aconfmgr apply` succeeds.
It warns when a unit to enable is missing and skips missing units to disable.

## Bootstrapping a new Arch Linux system

> [!WARNING]
> Do not share the EFI system partition with another operating system:
> archrc manages the entire partition.

### Create a KVM guest (optional)

The VM uses UEFI, a 44 GiB qcow2 disk, user-mode NAT and a VirtIO GPU with VirGL.
Run the VM commands as the same user so they connect to the same libvirt session.

1. On an Arch host with KVM and OpenGL support, install the VM tools:

```console
$ sudo pacman -S --needed qemu-desktop edk2-ovmf virt-manager
```

2. Place a dated `archlinux-YYYY.MM.DD-x86_64.iso` in `$XDG_DATA_HOME/libvirt/media/`
   (default `~/.local/share/libvirt/media/`).
3. Run `just vm <name>` as your regular user.
   If the VM doesn't exist, confirm creation to boot the newest dated ISO.
   Otherwise, the command starts the VM if it's shut off.
   In both cases, it opens the console in `virt-manager`.

- Run `just vm --create <name>` to skip the creation prompt.
- Run `just vm --destroy <name>` to open the deletion dialog.
- Run `just vm` to open Virtual Machine Manager.

### Boot the installer

Boot the Arch Linux ISO in UEFI mode and connect to the internet.
Download the provisioning script as root:

```console
# curl -fLO https://github.com/razor-x/archrc/raw/main/provision.sh
```

### Use an entire disk

For a fresh installation on a dedicated disk, run:

```console
# bash provision.sh
```

> [!TIP]
> You can test another branch instead of the default one:
>
> ```console
> # bash provision.sh --branch <branch>
> ```

Enter the hostname, username and target disk when prompted.
Check the disk model, serial number and size before confirming.
**Confirmation erases all partitions on the selected disk.**
The script creates a 2 GiB EFI system partition,
4 GiB of swap and an ext4 root partition using the remaining space.

### Bootstrap archrc

The script installs the base system and systemd-boot.
Set the root and user passwords when prompted.
The script opens a shell as the new user in `~/config/archrc` inside the chroot.
Run both commands before rebooting:

```console
$ ./bootstrap.sh
$ just apply --yes
```

`bootstrap.sh` saves the host's `fstab`.
It uses the root filesystem UUID to generate the loader entry.
Once Git is configured and authorized,
commit and push the changes from the local clone.

### Reboot into the new system

> [!TIP]
> Use `iwctl` to connect to Wi-Fi on first boot.

```console
$ exit
# reboot
```

## License

These configuration files are licensed under the MIT license.

## Warranty

This software is provided by the copyright holders and contributors "as is" and
any express or implied warranties, including, but not limited to, the implied
warranties of merchantability and fitness for a particular purpose are
disclaimed. In no event shall the copyright holder or contributors be liable for
any direct, indirect, incidental, special, exemplary, or consequential damages
(including, but not limited to, procurement of substitute goods or services;
loss of use, data, or profits; or business interruption) however caused and on
any theory of liability, whether in contract, strict liability, or tort
(including negligence or otherwise) arising in any way out of the use of this
software, even if advised of the possibility of such damage.
