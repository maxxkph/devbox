#!/usr/bin/env bash
# devbox: dev environment for remote VMs / agent boxes (Ubuntu).
# Safe to re-run. Usage: ./install.sh [--profile vm|container] [--only a,b] [--skip a,b]
set -euo pipefail

DEVBOX_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DEVBOX_DIR
# shellcheck source=lib/common.sh
. "$DEVBOX_DIR/lib/common.sh"

usage() {
  cat <<EOF
Usage: ./install.sh [options]

  --profile vm|container   default: auto (vm if systemd is running)
  --only  step,step        run only these steps (e.g. apt,dotfiles)
  --skip  step,step        skip these steps (e.g. orca)
  --list                   list steps
  -h, --help

Steps:
$(for s in "$DEVBOX_DIR"/steps/*.sh; do n="$(basename "$s" .sh)"; printf '  %-14s %s\n' "${n#*-}" "$(sed -n 's/^# desc: //p' "$s")"; done)
EOF
}

PROFILE="auto" ONLY="" SKIP=""
while [ $# -gt 0 ]; do
  case "$1" in
    --profile) PROFILE="$2"; shift 2 ;;
    --only)    ONLY=",$2,"; shift 2 ;;
    --skip)    SKIP=",$2,"; shift 2 ;;
    --list|-h|--help) usage; exit 0 ;;
    *) usage; die "unknown option: $1" ;;
  esac
done

if [ "$PROFILE" = "auto" ]; then
  if [ -d /run/systemd/system ]; then PROFILE="vm"; else PROFILE="container"; fi
fi
case "$PROFILE" in vm|container) ;; *) die "profile must be vm or container" ;; esac
export DEVBOX_PROFILE="$PROFILE"

[ -r /etc/os-release ] && . /etc/os-release
[ "${ID:-}" = "ubuntu" ] || [ "${ID_LIKE:-}" = "debian" ] || warn "untested distro: ${ID:-unknown}"

if [ -n "$SUDO" ] && ! sudo -n true 2>/dev/null; then
  log "sudo password needed for apt steps"
  sudo -v
fi

log "devbox profile=$PROFILE arch=$(dpkg --print-architecture) dir=$DEVBOX_DIR"

for step in "$DEVBOX_DIR"/steps/*.sh; do
  name="$(basename "$step" .sh)"; name="${name#*-}"
  if [ -n "$ONLY" ] && [[ "$ONLY" != *",$name,"* ]]; then continue; fi
  if [[ "$SKIP" == *",$name,"* ]]; then log "skip $name (flag)"; continue; fi
  log "step: $name"
  bash "$step"
done

echo
"$DEVBOX_DIR/bin/devbox" doctor || true
