#!/usr/bin/env bash
# desc: GitHub CLI from official apt repo
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

KEY=/etc/apt/keyrings/githubcli-archive-keyring.gpg
LIST=/etc/apt/sources.list.d/github-cli.list

if [ ! -s "$KEY" ]; then
  $SUDO mkdir -p -m 755 /etc/apt/keyrings
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | $SUDO tee "$KEY" >/dev/null
  $SUDO chmod go+r "$KEY"
fi
if [ ! -f "$LIST" ]; then
  echo "deb [arch=$(dpkg --print-architecture) signed-by=$KEY] https://cli.github.com/packages stable main" \
    | $SUDO tee "$LIST" >/dev/null
  $SUDO apt-get update -qq
fi
apt_install gh
ok "$(gh --version | head -1)"
