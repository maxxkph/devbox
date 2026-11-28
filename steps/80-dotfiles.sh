#!/usr/bin/env bash
# desc: link shell/git/tmux config into ~ (never overwrites ~/.bashrc or ~/.gitconfig)
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

H="$DEVBOX_DIR/home"

# bash: drop-in dir, loaded from ~/.bashrc
link "$H/.bashrc.d/devbox.sh" "$HOME/.bashrc.d/devbox.sh"
ensure_block "$HOME/.bashrc" <<'EOF'
for f in "$HOME"/.bashrc.d/*.sh; do [ -r "$f" ] && . "$f"; done
unset f
EOF

# PATH for login + non-interactive shells (agents often run `bash -lc`)
ensure_block "$HOME/.profile" <<'EOF'
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"
EOF

# tmux
link "$H/.tmux.conf" "$HOME/.tmux.conf"

# git: shared defaults via include; ~/.gitconfig stays local (identity, gh creds)
link "$H/.config/git/devbox.gitconfig" "$HOME/.config/git/devbox.gitconfig"
# shellcheck disable=SC2088  # literal ~ on purpose; git expands it
inc="~/.config/git/devbox.gitconfig"
if ! git config --global --get-all include.path 2>/dev/null | grep -qxF "$inc"; then
  git config --global --add include.path "$inc"
  ok "git include added"
fi

# devbox helper on PATH
link "$DEVBOX_DIR/bin/devbox" "$HOME/.local/bin/devbox"
