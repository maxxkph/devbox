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
        | OPENCODE_INSTALL_DIR="$HOME/.local/bin" bash -s -- --no-modify-path
      # older runs / installer fallback put it in ~/.opencode/bin
      if ! have opencode && [ -x "$HOME/.opencode/bin/opencode" ]; then
        ln -sf "$HOME/.opencode/bin/opencode" "$HOME/.local/bin/opencode"
      fi
      ;;
    agy)
      have agy || curl -fsSL https://antigravity.google/cli/install.sh | bash
      ;;
    *) warn "unknown agent: $a" ;;
  esac
  if have "$a"; then ok "$a"; else warn "$a not on PATH after install"; fi
done
