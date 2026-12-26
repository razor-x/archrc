save:
    sudo pacman --sync --refresh --refresh
    aconfmgr --config config save

apply:
    sudo pacman --sync --refresh --refresh
    aconfmgr --config config apply

    # Apply again to ensure units installed by new packages are enabled.
    aconfmgr --config config apply

    sudo locale-gen
    sudo mkinitcpio --preset linux
    sudo pkgfile --update
    fish --command fish_update_completions

format:
    rumdl fmt .
    shfmt --write *.sh config/*.sh
    just --fmt

check:
    shfmt --diff *.sh config/*.sh
    for file in *.sh config/*.sh; do \
        bash -n "$file" || exit 1; \
    done
    shellcheck --shell=bash *.sh config/*.sh
    just --fmt --check

check-config:
    aconfmgr --config config check
