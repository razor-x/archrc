save:
    sudo pacman --sync --refresh --refresh
    aconfmgr --config config save

apply:
    sudo pacman --sync --refresh --refresh
    unit_dir=$(mktemp --directory) && \
        trap 'rm --recursive --force "$unit_dir"' EXIT && \
        ARCHRC_SYSTEMD_DIR="$unit_dir" aconfmgr --config config apply && \
        ./tools/post-apply.sh "$unit_dir"

    sudo locale-gen
    sudo mkinitcpio --preset linux
    sudo pkgfile --update
    fish --command fish_update_completions

make-vm name="":
    ./tools/make-vm.sh {{ quote(name) }}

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
