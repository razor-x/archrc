#!/bin/bash

function SystemdEnable() {
  [[ $# -ne 1 ]] && FatalError "Expected 1 argument, got $#."
  if [[ -n ${ARCHRC_SYSTEMD_DIR:-} ]]; then
    printf '%s\n' "$1" >>"$ARCHRC_SYSTEMD_DIR/enable"
  fi
}

function SystemdDisable() {
  [[ $# -ne 1 ]] && FatalError "Expected 1 argument, got $#."
  if [[ -n ${ARCHRC_SYSTEMD_DIR:-} ]]; then
    printf '%s\n' "$1" >>"$ARCHRC_SYSTEMD_DIR/disable"
  fi
}
