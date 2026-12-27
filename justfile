save:
    sudo pacman --sync --refresh --refresh
    aconfmgr --config config save

[arg('yes', long, value='--yes')]
apply yes="":
    sudo pacman --sync --refresh --refresh
    unit_dir=$(mktemp --directory) && \
        trap 'rm --recursive --force "$unit_dir"' EXIT && \
        ARCHRC_SYSTEMD_DIR="$unit_dir" \
            aconfmgr --config config {{ yes }} apply && \
        ./tools/post-apply.sh "$unit_dir"

    sudo locale-gen
    sudo mkinitcpio --preset linux
    sudo pkgfile --update
    fish --command fish_update_completions

make-vm name="":
    ./tools/make-vm.sh {{ quote(name) }}

vm name="":
    #!/bin/bash
    set -eu
    name={{ quote(name) }}
    uri=qemu:///session
    if [[ -z $name ]]; then
      exec virt-manager --fork --connect "$uri"
    fi
    state=$(LC_ALL=C virsh --connect "$uri" domstate "$name")
    if [[ $state == 'shut off' ]]; then
      virsh --connect "$uri" start "$name"
    fi
    virt-manager --fork --connect "$uri" --show-domain-console "$name"

destroy-vm name:
    virt-manager --fork --connect qemu:///session \
        --show-domain-delete {{ quote(name) }}

format:
    rumdl fmt .
    shfmt --write *.sh config/*.sh tools/*.sh
    just --fmt

check:
    shfmt --diff *.sh config/*.sh tools/*.sh
    for file in *.sh config/*.sh tools/*.sh; do \
        bash -n "$file" || exit 1; \
    done
    shellcheck --shell=bash *.sh config/*.sh tools/*.sh
    just --fmt --check

check-config:
    aconfmgr --config config check
