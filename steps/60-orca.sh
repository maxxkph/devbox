#!/usr/bin/env bash
# desc: Orca server (orca-ide .deb, vm only)
set -euo pipefail
. "$DEVBOX_DIR/lib/common.sh"

is_vm || { log "orca: container profile, skipped"; exit 0; }

ver="${ORCA_VERSION:-}"
if [ -z "$ver" ]; then
  ver="$(curl -fsSL https://api.github.com/repos/stablyai/orca/releases/latest | jq -r .tag_name || true)"
  ver="${ver#v}"
fi
[ -n "$ver" ] && [ "$ver" != "null" ] || die "orca: could not resolve latest version; set ORCA_VERSION=x.y.z"

installed="$(dpkg-query -W -f='${Version}' orca-ide 2>/dev/null || true)"
if [ "$installed" = "$ver" ]; then
  ok "orca-ide $ver already installed"
  exit 0
fi

arch="$(dpkg --print-architecture)"
deb="orca-ide_${ver}_${arch}.deb"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
chmod 755 "$tmp"   # let apt's _apt user read the .deb (silences sandbox note)
url="https://github.com/stablyai/orca/releases/download/v${ver}/${deb}"
log "downloading $deb (large; progress below)"
curl -fL --retry 3 --progress-bar -o "$tmp/$deb" "$url" </dev/null
$SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y "$tmp/$deb"
ok "orca-ide $ver"
