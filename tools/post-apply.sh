#!/bin/bash

set -o errexit -o nounset -o pipefail

unit_dir=${1:?Expected the systemd unit directory}

for action in enable disable; do
  [[ -s $unit_dir/$action ]] || continue
  units=()
  while read -r unit; do
    [[ $unit == *.* ]] || unit+=.service
    if systemctl --root=/ list-unit-files "$unit" >/dev/null; then
      units+=("$unit")
    elif [[ $action == enable ]]; then
      echo "Unit not found: $unit" >&2
    fi
  done <"$unit_dir/$action"

  if ((${#units[@]})); then
    sudo systemctl "$action" -- "${units[@]}"
  fi
done
