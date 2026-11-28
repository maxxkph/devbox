#!/usr/bin/env bash
# desc: agent CLIs: claude, opencode, agy (codex comes from mise)
# Config for these lives in a separate step later; this only installs binaries.
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

# Pick subset with DEVBOX_AGENTS="claude opencode agy"
AGENTS="${DEVBOX_AGENTS:-claude opencode agy}"

for a in $AGENTS; do
  case "$a" in
    claude)
      have claude || curl -fsSL https://claude.ai/install.sh | bash
      ;;
    opencode)
      have opencode || curl -fsSL https://opencode.ai/install \
        | XDG_BIN_DIR="$HOME/.local/bin" bash -s -- --no-modify-path
      ;;
    agy)
      have agy || curl -fsSL https://antigravity.google/cli/install.sh | bash
      ;;
    *) warn "unknown agent: $a" ;;
  esac
  if have "$a"; then ok "$a"; else warn "$a not on PATH after install"; fi
done
