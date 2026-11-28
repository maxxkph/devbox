#!/usr/bin/env bash
# desc: user services survive logout (loginctl linger, vm only)
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

is_vm || { log "services: container profile, skipped"; exit 0; }

if [ "$(loginctl show-user "$USER" -p Linger --value 2>/dev/null || echo no)" != "yes" ]; then
  $SUDO loginctl enable-linger "$USER"
fi
ok "linger enabled for $USER"
