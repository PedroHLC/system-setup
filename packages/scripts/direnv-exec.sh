#!/usr/bin/env bash
if ! command -v nix >/dev/null; then
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

if [ -z "${__HM_SESS_VARS_SOURCED:-}" ]; then
  . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
fi

if [ -z "${DIRENV_FILE:-}" ] && [ -e ./.envrc ]; then
  eval "$(direnv export bash 2>/dev/null)"
fi

function either_exec() {
  [ -z "$1" ] && shift
  exec "$@"
}

#extra-env

either_exec "${HARDCODED_EXECUTABLE:-}" "$@"
