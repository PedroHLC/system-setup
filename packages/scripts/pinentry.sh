#!/usr/bin/env sh
set -eu

if [ "${PINENTRY_USER_DATA:-}" = "tui" ]; then
  exec "@PINENTRY_TUI@" "$@"
else
  exec "@PINENTRY_GUI@" "$@"
fi
