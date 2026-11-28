# shellcheck shell=bash
# Shared helpers for devbox steps. Sourced, not executed.

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m ✓\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m !\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m ✗\033[0m %s\n' "$*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

if [ "$(id -u)" -eq 0 ]; then SUDO=""; else SUDO="sudo"; fi
export SUDO

apt_install() {
  $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$@"
}

# Install packages one by one, warn (not fail) on ones missing from this release.
apt_install_optional() {
  local p
  for p in "$@"; do
    apt_install "$p" >/dev/null 2>&1 || warn "apt: $p not available, skipped"
  done
}

# Symlink $1 -> $2. Existing non-matching file/link is moved to $2.bak.<ts>.
link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return 0
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.bak.$(date +%s)"
    warn "backed up existing $dest"
  fi
  ln -s "$src" "$dest"
  ok "linked $dest"
}

# Write/replace a marked block in a file (idempotent).
# usage: ensure_block FILE <<'EOF' ... EOF
ensure_block() {
  local file="$1" begin="# >>> devbox >>>" end="# <<< devbox <<<" body tmp
  body="$(cat)"
  touch "$file"
  tmp="$(mktemp)"
  awk -v b="$begin" -v e="$end" '
    $0==b {skip=1; next}
    $0==e {skip=0; next}
    !skip {print}
  ' "$file" > "$tmp"
  { cat "$tmp"; printf '%s\n%s\n%s\n' "$begin" "$body" "$end"; } > "$file"
  rm -f "$tmp"
}

# vm = systemd running. DEVBOX_PROFILE (set by install.sh) wins; else auto-detect
# so `devbox setup` run on its own still sees tailscale/orca.
is_vm() {
  case "${DEVBOX_PROFILE:-}" in
    vm) return 0 ;; container) return 1 ;;
    *) [ -d /run/systemd/system ] ;;
  esac
}

# Make freshly installed user tools visible to later steps.
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"
