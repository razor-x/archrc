[private]
default:
    @just --list

save:
    aconfmgr --config config save

[arg('yes', long, value='--yes')]
apply yes="":
    unit_dir=$(mktemp --directory) && \
        trap 'rm --recursive --force "$unit_dir"' EXIT && \
        ARCHRC_SYSTEMD_DIR="$unit_dir" \
            aconfmgr --config config {{ yes }} apply && \
        ./tools/post-apply.sh "$unit_dir"

    sudo locale-gen
    sudo systemd-hwdb update
    sudo mkinitcpio --preset linux
    sudo pkgfile --update
    fish --command fish_update_completions

[arg('create', long, value='--create')]
[arg('destroy', long, value='--destroy')]
vm name="" create="" destroy="":
    ./tools/vm.sh {{ quote(name) }} {{ create }} {{ destroy }}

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
