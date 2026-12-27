# Repository guide

## aconfmgr source

- Treat `config/` as authoritative.
  Inspect and edit managed files under `config/files/`, not on the running system.
  Check the matching `CopyFile` or `CopyFileTo` declaration for the target path,
  file mode, and any hostname-specific source.
- Treat `config/99-unsorted.sh` as pending review.
  Put new declarations in the numbered script for the relevant topic.
  When sorting saved changes, move each reviewed entry to its section and
  leave unrelated entries alone.
- Before changing systemd units, read "Managing systemd units" in `README.md`.
  To disable a unit, replace `SystemdEnable` with `SystemdDisable` rather
  than deleting the declaration.

## Configuration pitfalls

When a setting prevents a non-obvious failure, explain why beside the setting.
If there's no natural place for a comment, record the pitfall here.

- Let `tuigreet` launch Mango from its `.desktop` entry.
  `--cmd mango` runs the same executable but skips the session metadata,
  so `tuigreet` no longer sets `XDG_SESSION_TYPE=wayland` for that launch.

## Workflow

- Document what users need to know to use the system,
  not everything the system does.
  A code change alone is not a reason to update documentation.
  If existing instructions become obsolete,
  prefer removing them over explaining the replacement behavior.
- Inspect comparable declarations before editing and follow their conventions.
  Use long CLI flags when available.
- In shell scripts, use `install` with an explicit `--mode` when deploying files
  to the system.
  Use `cp` for ordinary copies, such as saving `fstab` or copying a template.
- Manually wrap shell commands at 80 columns in scripts and the justfile.
  `shfmt` does not wrap long lines.
- Run `just format` and `just check` for shell scripts and the justfile.
  For aconfmgr changes, also run `just check-config` when available.
  Report any failures or skipped checks.
- Leave `just save`, `just apply`, and `bootstrap.sh` to the user.
  `just save` can write unrelated host changes into the repository.
