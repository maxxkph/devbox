#!/usr/bin/env bash
# desc: mise + runtimes from home/.config/mise/config.toml (node LTS, codex)
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

if ! have mise; then
  curl -fsSL https://mise.run | MISE_INSTALL_PATH="$HOME/.local/bin/mise" sh
fi

link "$DEVBOX_DIR/home/.config/mise/config.toml" "$HOME/.config/mise/config.toml"

mise trust --quiet "$HOME/.config/mise/config.toml" 2>/dev/null || true
mise install node          # npm-backed tools need node first
mise install
mise reshim
ok "mise $(mise --version | awk '{print $1}'), node $(mise exec -- node --version)"
