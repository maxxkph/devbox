#!/bin/sh
# devbox bootstrap — fresh Ubuntu → clone devbox → install → interactive setup (logins).
#
#   curl -fsSL https://raw.githubusercontent.com/maxxkph/devbox/main/bootstrap.sh | sh -s --
#   curl -fsSL .../bootstrap.sh | sh -s -- --skip orca      # args go to install.sh
#
# POSIX sh on purpose (runs under dash). Wrapped in main so a partial download runs nothing.
set -eu

main() {
  REPO_URL="${DEVBOX_REPO_URL:-https://github.com/maxxkph/devbox.git}"
  DEST="${DEVBOX_DIR:-$HOME/devbox}"

  say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
  SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"

  if ! command -v git >/dev/null 2>&1; then
    say "installing git"
    $SUDO apt-get update -qq
    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq git ca-certificates curl >/dev/null
  fi

  if [ -d "$DEST/.git" ]; then
    say "updating $DEST"
    git -C "$DEST" pull --ff-only
  else
    say "cloning devbox → $DEST"
    git clone --depth 1 "$REPO_URL" "$DEST"
  fi

  # Prompts need the terminal, not the curl pipe.
  if (: </dev/tty) 2>/dev/null; then
    exec "$DEST/install.sh" "$@" </dev/tty
  else
    exec "$DEST/install.sh" "$@"
  fi
}

main "$@"
