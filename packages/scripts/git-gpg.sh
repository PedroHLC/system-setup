#!/usr/bin/env sh
set -eu

# Git pipes all three standard descriptors during signing. Look up the
# controlling terminal for this process, since GPG_TTY can be inherited.
read -r terminal <<EOF
$("@PS@" -p "$$" -o tty=)
EOF
if [ -n "$terminal" ] && [ -c "/dev/$terminal" ]; then
  export GPG_TTY="/dev/$terminal"
  if [ -n "${SSH_CONNECTION:-}" ]; then
    export PINENTRY_USER_DATA=tui
  fi
else
  unset GPG_TTY
  export PINENTRY_USER_DATA=gui
  if [ -n "${SSH_CONNECTION:-}" ]; then
    # A cached unlock can still sign. Fail promptly if a prompt is needed.
    set -- --pinentry-mode error "$@"
  fi
fi

exec "@GPG@" "$@"
