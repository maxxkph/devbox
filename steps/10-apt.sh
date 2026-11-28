#!/usr/bin/env bash
# desc: base packages (git, build tools, search/json tools, tmux)
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

$SUDO apt-get update -qq

apt_install \
  ca-certificates curl wget gnupg git openssh-client \
  build-essential pkg-config unzip zip xz-utils \
  jq ripgrep fd-find fzf tree tmux htop less vim-tiny \
  python3 python3-venv locales

# Nice-to-have; don't fail if a release lacks them.
apt_install_optional procps file bash-completion

# Ubuntu names fd "fdfind"; expose standard name.
mkdir -p "$HOME/.local/bin"
if have fdfind && ! have fd; then
  ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
  ok "fd -> fdfind"
fi

# UTF-8 locale so tmux/agents render correctly.
if ! locale -a 2>/dev/null | grep -qi '^en_US\.utf-\?8$'; then
  $SUDO locale-gen en_US.UTF-8 >/dev/null
fi
ok "base packages"
