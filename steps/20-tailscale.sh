#!/usr/bin/env bash
# desc: tailscale (vm only; login is manual)
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

is_vm || { log "tailscale: container profile, skipped"; exit 0; }

if ! have tailscale; then
  curl -fsSL https://tailscale.com/install.sh | sh
fi
$SUDO systemctl enable --now tailscaled >/dev/null
ok "tailscale $(tailscale version | head -1)"
